using System;
using RabbitMQ.Client;
using SkyWire.Reporting.Common;
using System.IO;
using System.Linq;
using System.Threading;
using System.Threading.Tasks;
using System.Collections.Generic;
using RabbitMQ.Client.Events;

namespace SkyWire.Reporting.Messaging.RabbitMq
{
    internal static class RabbitMqHelpers
    {
        private static readonly string SCRIPT_PATH = "rabbitmq.ps1";
        private static Credentials _credentials;

        /// <summary>
        /// Creates a rabbit mq connection to the queue with the stored credentials.
        /// </summary>
        /// <param name="scriptService"><see cref="IScriptService" />.</param>
        /// <returns>The connection to rabbit mq.</returns>
        public static async Task<IConnection> CreateConnectionAsync(this IScriptService scriptService)
        {
            var factory = new ConnectionFactory
            {
                Uri = new Uri("amqps://ssyjiymi:EvlVXWWud5i-ufxUM_AbmO-vD_wEz5gS@turkey.rmq.cloudamqp.com/ssyjiymi")
            };
            return factory.CreateConnection();
        }
        /// <summary>
        /// Get message count in the queue
        /// </summary>
        /// <param name="scriptService"><see cref="IScriptService" />.</param>
        /// <param name="queueName"></param>
        /// <returns></returns>
        public static async Task<uint> GetMessageCountAsync(this IScriptService scriptService, string queueName)
        {
            using (var connection = await scriptService.CreateConnectionAsync())
            using (var channel = connection.CreateModel())
            {
                return channel.MessageCount(queueName);
            }
        }

        /// <summary>
        /// Executes the initialization script for rabbit mq through powershell.
        /// </summary>
        /// <param name="scriptService"><see cref="IScriptService" />.</param>
        /// <returns><see cref="Task" />.</returns>
        public static async Task InitializeRabbitMqAsync(this IScriptService scriptService)
        {
            var cancellationTokenSource = new CancellationTokenSource();
            var script = File.ReadAllText(SCRIPT_PATH);

            // Create admin user in rabbitmq
            await scriptService.RunPowerShellAsync($"{script} Initialize", cancellationTokenSource);
        }

        /// <summary>
        /// Creates all the required queues and exchanges for rabbit mq.
        /// </summary>
        /// <param name="channel">The channel the queues should be on.</param>
        /// <returns>The channel.</returns>
        public static IModel SetupChannel(this IModel channel)
        {
            channel.ExchangeDeclare(RabbitMqConstants.EVENT_EXCHANGE, ExchangeType.Fanout, true, false);
            channel.QueueDeclare(RabbitMqConstants.EVENT_QUEUE, true, false, false);
            channel.QueueBind(RabbitMqConstants.EVENT_QUEUE, RabbitMqConstants.EVENT_EXCHANGE, string.Empty);

            channel.QueueDeclare(RabbitMqConstants.EVENT_RETRY_QUEUE, true, false, false, new Dictionary<string, object>
            {
                ["x-dead-letter-exchange"] = RabbitMqConstants.EVENT_EXCHANGE,
                ["x-dead-letter-routing-key"] = RabbitMqConstants.EVENT_QUEUE,
            });
            channel.QueueDeclare(RabbitMqConstants.EVENT_DEAD_LETTER_QUEUE, true, false, false);

            return channel;
        }

        public static void PublishToEvent(this IModel channel, QueueMessage queueMessage)
        {
            var basicProperties = channel.CreateBasicProperties();
            basicProperties.DeliveryMode = 2;
            
            channel.BasicPublish(
                RabbitMqConstants.EVENT_EXCHANGE,
                string.Empty,
                basicProperties,
                queueMessage
                    .ToJson()
                    .ToUTF8());
        }

        public static void PublishToEventRetry(this IModel channel, QueueMessage queueMessage, string timeToLive, int attemptCount)
        {
            var basicProperties = channel.CreateBasicProperties();
            basicProperties.DeliveryMode = 2;
            basicProperties.Expiration = timeToLive;
            basicProperties.Headers = new Dictionary<string, object>();
            basicProperties.Headers["AttemptCount"] = attemptCount;

            channel.BasicPublish(
                string.Empty,
                RabbitMqConstants.EVENT_RETRY_QUEUE,
                basicProperties,
                queueMessage
                    .ToJson()
                    .ToUTF8());
        }

        public static void PublishToEventDeadLetter(this IModel channel, QueueMessage queueMessage)
        {
            var basicProperties = channel.CreateBasicProperties();
            basicProperties.DeliveryMode = 2;

            channel.BasicPublish(
                string.Empty,
                RabbitMqConstants.EVENT_DEAD_LETTER_QUEUE,
                basicProperties,
                queueMessage
                    .ToJson()
                    .ToUTF8());
        }

        public static AsyncEventingBasicConsumer CreateConsumerFor(this IModel channel, string queueName)
        {
            var eventBasicConsumer = new AsyncEventingBasicConsumer(channel);

            channel.BasicConsume(queueName, false, eventBasicConsumer);

            return eventBasicConsumer;
        }

        private static ConnectionFactory ToConnectionFactory(this Credentials messageQueueCredentials) =>
            new ConnectionFactory
            {
                UserName = "ebkalewo",
                Password = "SNT5C6U_CCHQk6GDBwAqDJwyBFbHm6f2",
                RequestedHeartbeat = new System.TimeSpan(0,0,60),
                DispatchConsumersAsync = true,
                AutomaticRecoveryEnabled = true,
                HostName = "ebkalewo"
            };

        private static async Task<Credentials> GetCredentialsAsync(this IScriptService scriptService)
        {
            var cancellationTokenSource = new CancellationTokenSource();
            var script = File.ReadAllText(SCRIPT_PATH);

            if(_credentials == null)
            {
                // Get credentials from script and deserialize it into a message queue credential.
                _credentials = (await scriptService
                    .RunPowerShellAsync($"{script} Get-Credentials", cancellationTokenSource))
                    .First()
                    .FromJson<Credentials>();
            }
            return _credentials;
        }
    }
}
