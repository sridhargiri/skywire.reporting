using log4net;
using RabbitMQ.Client;
using RabbitMQ.Client.Events;
using RabbitMQ.Client.Exceptions;
using SkyWire.Reporting.Common;
using System;
using System.Configuration;
using System.Linq;
using System.Collections.Generic;
using System.Threading;
using System.Threading.Tasks;

namespace SkyWire.Reporting.Messaging.RabbitMq
{
    public class RabbitMqMessageListener : IMessageListener
    {
		private const string AttemptCountKey = "AttemptCount";
		private static readonly ILog Log = LogManager.GetLogger(System.Reflection.MethodBase.GetCurrentMethod().DeclaringType);

        private readonly IScriptService _scriptService;
        private readonly IQueueStrategyFactory _queueStrategyFactory;

        private IConnection _connection;
        private IModel _channel;

        private EventingBasicConsumer _eventQueueConsumer;

        private bool _isDisposed;

        public RabbitMqMessageListener(
            IScriptService scriptService,
            IQueueStrategyFactory queueStrategyFactory)
        {
            _scriptService = scriptService;
            _queueStrategyFactory = queueStrategyFactory;
        }

        #region IMessageListener
        public async Task StartAsync()
        {
            try
            {
                Log.Debug("Initializing RabbitMQ.");
                //await _scriptService.InitializeRabbitMqAsync();

                Log.Debug(">> Connection started.");
                _connection = await _scriptService.CreateConnectionAsync();

                Log.Debug(">> Connection created successfully.");

                await this.ResumeAsync();

                Log.Debug(">> Listening for messages.");
            }
            catch(BrokerUnreachableException brokerUnreachableException)
            {
                Log.Error(brokerUnreachableException);

                // Attempt reconnection in 30 seconds.
                await Task.Delay(30000);
                await this.StartAsync();
            }
        }

        public async Task StopAsync()
        {
            try
            {
                await this.PauseAsync();

                if (_channel != null)
                    _channel.Close();

                if (_connection != null)
                    _connection.Close();
            }
            catch (Exception exception)
            {
                Log.Error(exception);
            }
        }

        public async Task PauseAsync()
        {
            try
            {
                Log.Info("Closing consumers.");

                if (_eventQueueConsumer != null)
                    _eventQueueConsumer.Received -= this.MessageReceived;

                if (_channel != null)
                    _channel.Close();

                foreach (var queueStrategyFactories in _queueStrategyFactory.CreateAll())
                {
                    Log.Debug($"Waiting for {queueStrategyFactories.Name} to complete.");
                    await queueStrategyFactories.WaitAsync();
                }
            }
            catch (Exception exception)
            {
                Log.Error(exception);
            }
        }

        public Task ResumeAsync()
        {
            Log.Info("Creating consumers.");

            // Create channels.
            _channel = _connection
                .CreateModel();
            _channel.QueueDeclare("skywire.event",
            durable: true,
            exclusive: false,
            autoDelete: false,
            arguments: null);
            var consumer = new EventingBasicConsumer(_channel);
            _channel.BasicConsume("skywire.event", true, consumer);


            //_eventQueueConsumer = _channel.CreateConsumerFor(RabbitMqConstants.EVENT_QUEUE);

            //TODO: find out why this is broken
            //_channel.BasicQos(0, 500, true);

            consumer.Received += this.MessageReceived;
            return Task.CompletedTask;
        }
        #endregion


        #region IDisposable
        public void Dispose()
        {
            this.Dispose(true);
            GC.SuppressFinalize(this);
        }

        private async void Dispose(bool disposing)
        {
            if (_isDisposed)
                return;

            if (disposing)
                await this.StopAsync();

            _isDisposed = true;
        }
        #endregion

        private void MessageReceived(object sender, BasicDeliverEventArgs e)
        {
            try
			{
				var message = e.Body.ToArray().FromUTF8().FromJson<QueueMessage>();
				message.AttemptCount = ParseAttemptCount(e);
				message.SetupAckMessage(BasicAckMessage, BasicRejectMessage, e.DeliveryTag);

			 _queueStrategyFactory
				 .Create(e.Exchange)
				 .ExecuteAsync(message);
			}
			catch (Exception exception)
            {
                Log.Error(exception);
            }
			finally
			{
				//await Task.Yield();
			}
		}

		private static int ParseAttemptCount(BasicDeliverEventArgs e)
		{
            int attemptCount = 0;
            var headers = e.BasicProperties.Headers;
            if (headers != null && headers.ContainsKey(AttemptCountKey))
			{
				if (int.TryParse(e.BasicProperties.Headers[AttemptCountKey].ToString(), out int count))
				{
                    attemptCount = count;
				}
			}
            return attemptCount;
		}

		private void BasicAckMessage(ulong deliveryTag, bool multiple)
		{
            _channel.BasicAck(deliveryTag, multiple); 
        }

        private void BasicRejectMessage(ulong deliveryTag, bool requeue)
        {
            _channel.BasicReject(deliveryTag, requeue);
        }
    }
}
