namespace SkyWire.Reporting.Messaging.RabbitMq
{
    public class RabbitMqConstants
    {
        public const string EVENT_EXCHANGE = "skywire.event";
        public const string EVENT_QUEUE = "skywire.event";
        public const string EVENT_RETRY_QUEUE = "skywire.event.retry";
        public const string EVENT_DEAD_LETTER_QUEUE = "skywire.event.deadletter";
    }
}
