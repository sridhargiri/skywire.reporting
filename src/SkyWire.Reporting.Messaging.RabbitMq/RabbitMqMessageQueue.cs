using RabbitMQ.Client;
using SkyWire.Reporting.Common;
using System;
using System.Collections.Generic;
using System.Configuration;
using System.Threading.Tasks;

namespace SkyWire.Reporting.Messaging.RabbitMq
{
    public class RabbitMqMessageQueue : IMessageQueue
    {
        private static readonly IDictionary<string, Action<IModel, QueueMessage>> MESSAGE_QUEUE_MAPPINGS = new Dictionary<string, Action<IModel, QueueMessage>>
        {
            [RabbitMqConstants.EVENT_QUEUE] = (c, q) => c.PublishToEvent(q),
            [RabbitMqConstants.EVENT_RETRY_QUEUE] = (c, q) => c.PublishToEventRetry(q, ConfigurationManager.AppSettings[SettingsKeys.RETRY_INTERVAL], q.AttemptCount),
            [RabbitMqConstants.EVENT_DEAD_LETTER_QUEUE] = (c, q) => c.PublishToEventDeadLetter(q),
        };

        private readonly IScriptService _scriptService;

        public RabbitMqMessageQueue(IScriptService scriptService)
        {
            _scriptService = scriptService;
        }

        public async Task QueueAsync(string queueName, QueueMessage queueMessage)
        {
            using (var connection = await _scriptService.CreateConnectionAsync())
            using (var channel = connection.CreateModel())
            {
                MESSAGE_QUEUE_MAPPINGS[queueName](channel, queueMessage);
            }
        }
    }
}
