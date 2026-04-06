namespace SkyWire.Reporting.Messaging.RabbitMq
{
    internal class SettingsKeys
    {
        public const string RECONNECT_INTERVAL = "Messaging.ReconnectInterval";
        public const string NUMBER_OF_ATTEMPTS = "Messaging.NumberOfAttempts";
        public const string RETRY_INTERVAL = "Messaging.RetryInterval";
        public const string DEAD_LETTER_INTERVAL = "Messaging.DeadLetterInterval";
        public const string BATCH_MESSAGE_COUNT = "Messaging.BatchMessageCount";
    }
}
