using System.Threading.Tasks;

namespace SkyWire.Reporting.Messaging
{
    public interface IMessageQueue
    {
        Task QueueAsync(string queueName, QueueMessage queueMessage);
    }
}
