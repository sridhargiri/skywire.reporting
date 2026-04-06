using log4net;
using SkyWire.Reporting.Infrastructure;
using System;
using System.Collections.Concurrent;
using System.Threading;
using System.Threading.Tasks;
using Timer = System.Timers.Timer;
using System.Timers;
using System.Configuration;
using SkyWire.Reporting.Common;
using System.Linq;
using System.Collections.Generic;

namespace SkyWire.Reporting.Messaging.RabbitMq
{
    public class RabbitMqAuditEventQueueStrategy : IQueueStrategy
    {
        private const int CheckQueueTimerTimeout = 5000;
        private static readonly ILog Log = LogManager.GetLogger(System.Reflection.MethodBase.GetCurrentMethod().DeclaringType);
        private static readonly SemaphoreSlim Locker = new SemaphoreSlim(1, 1);
        private readonly IEmailService _emailService;
        private readonly IScriptService _scriptService;
        private readonly IPipelineService _pipelineService;
        private readonly IEventService _eventService;
        private readonly IMessageQueue _messageQueue;
        private readonly int _numberOfAttempts;
        private readonly int _batchCount;
        private readonly Timer _timer;
        private readonly Timer _deadLettertimer;
        private int _deadLetterCount;

        private BlockingCollection<QueueMessage> _queueMessages;

        public RabbitMqAuditEventQueueStrategy(
            IEmailService emailService,
            IEventService eventService,
            IMessageQueue messageQueue,
            IPipelineService pipelineService,
            IScriptService scriptService)
        {
            _pipelineService = pipelineService;
            _scriptService = scriptService;
            _emailService = emailService;
            _eventService = eventService;
            _messageQueue = messageQueue;

            _numberOfAttempts = ConfigurationManager
                .AppSettings[SettingsKeys.NUMBER_OF_ATTEMPTS]
                .ConvertTo<int>();

            _batchCount = ConfigurationManager
                .AppSettings[SettingsKeys.BATCH_MESSAGE_COUNT]
                .ConvertTo<int>();

            _queueMessages = new BlockingCollection<QueueMessage>(_batchCount);

            _timer = new Timer(2000);
            _timer.Elapsed += this.TimerElapsed;
            _timer.Start();

            _deadLettertimer = new Timer(CheckQueueTimerTimeout);
            _deadLettertimer.Elapsed += this.PollDeadLetterQueueForCount;
            _deadLettertimer.Start();
        }

        public string Name => RabbitMqConstants.EVENT_EXCHANGE;

        public async Task ExecuteAsync(QueueMessage queueMessage)
        {
            await Task.Run(() =>
            {
                try
                {
                    _queueMessages.Add(queueMessage);
                }
                catch (Exception exception)
                {
                    Log.Error(exception);
                }
            });
        }

        public async Task WaitAsync()
        {
            // Wait on semaphore to until work is complete.
            await Locker.WaitAsync();
            Locker.Release();
        }

        private async void TimerElapsed(object sender, ElapsedEventArgs elapsedEventArgs)
        {
            await Locker.WaitAsync();
            await this.ProcessEvents();
            Locker.Release();
        }

        private async Task ProcessEvents()
        {
            _timer.Stop();
            List<QueueMessage> processingMessages = new List<QueueMessage>();
            try
            {
                //Take as many messages as we can from the _queueMessages
                var count = _queueMessages.Count;
                for (int i = 0; i < count; i++)
                {
                    var msg = _queueMessages.Take();
                    processingMessages.Add(msg);
                }

                //loop and process entire batch until we run out of messages
                while (processingMessages != null && processingMessages.Count > 0)
                {
                    try
                    {
                        //TODO: bring in the unit of work and handle the db in a transaction
                        //process audit events all together
                        var auditEvents = processingMessages.Select(m => m.Content.FromJson<AuditEvent>());
                        await _eventService.AddAllAsync(auditEvents);

                        //group messages together for pipeline execution
                        var queueMessages = auditEvents
                        .GroupBy(a => a.Action);

                        //foreach pipeline group execute the proper pipline
                        foreach (var messageGroup in queueMessages)
                        {
                            await _pipelineService.ExecuteAsync(messageGroup);
                        }
                    }
                    catch (Exception exception)
                    {
                        Log.Error(exception);

                        //the batch of messages failed either send them to the deadletter or retry queue.
                        foreach (var failedQueueMessage in processingMessages)
                        {
                            if (failedQueueMessage.AttemptCount > _numberOfAttempts)
                            {
                                await _messageQueue.QueueAsync(RabbitMqConstants.EVENT_DEAD_LETTER_QUEUE, failedQueueMessage);
                            }
                            else
                            {
                                //add one to the attempCount. This is added as a header on the 
                                failedQueueMessage.AttemptCount++;
                                await _messageQueue.QueueAsync(RabbitMqConstants.EVENT_RETRY_QUEUE, failedQueueMessage);
                            }
                        }
                    }
                    finally
                    {
                        //ack all messages here as they were processed.
                        processingMessages.ForEach(m => m.BasicAckMessage(false));
                    }

                    //check if there are enough messages that arrived while processing
                    //so we can just loop and process again instead of waiting for timer.
                    processingMessages.Clear();
                    if (_queueMessages.Count >= _batchCount)
                    {
                        count = _queueMessages.Count;
                        for (int i = 0; i < count; i++)
                        {
                            var msg = _queueMessages.Take();
                            processingMessages.Add(msg);
                        }
                    }
                }
            }
            catch (Exception exception)
            {
                Log.Error(exception);
            }
            finally
            {
                _timer.Start();
            }
        }

        /// <summary>
        /// This is ran on a timed bases and will poll the deadletter queue to get a count and send email if nescessary.
        /// </summary>
        /// <returns></returns>
        private async void PollDeadLetterQueueForCount(object sender, ElapsedEventArgs elapsedEventArgs)
        {
            try
            {
                _deadLettertimer.Stop();

                var newDeadCount = await _scriptService.GetMessageCountAsync(RabbitMqConstants.EVENT_DEAD_LETTER_QUEUE);
                if (_deadLetterCount == 0 && newDeadCount > 0) //if there were no deadletters, but now there is some send emai
                {
                    string emailBody = ConfigurationManager.AppSettings["SendingEmailDeadMessageReceived"];
                    _emailService.SendMail(emailBody);
                }
                else if (_deadLetterCount > 0 && newDeadCount == 0) //If there was deadletters and now there is not send email.
                {
                    string emailBody = ConfigurationManager.AppSettings["SendingEmailDeadMessageEmpty"];
                    _emailService.SendMail(emailBody);
                }

                Interlocked.Exchange(ref _deadLetterCount, (int)newDeadCount);
            }
            catch (Exception exception)
            {
                Log.Error(exception);
            }
            finally
            {
                _deadLettertimer.Start();
            }
        }
    }
}
