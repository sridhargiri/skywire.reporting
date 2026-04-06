using System.Threading.Tasks;

namespace SkyWire.Reporting.Messaging
{
    /// <summary>
    /// Represents how a message in the queue should be processed.
    /// </summary>
    public interface IQueueStrategy
    {
        /// <summary>
        /// The name representing what should be processed.
        /// </summary>
        string Name { get; }

        /// <summary>
        /// Processess an audit event that was received from a queue.
        /// </summary>
        /// <param name="auditEvent"></param>
        /// <returns></returns>
        Task ExecuteAsync(QueueMessage queueMessage);

        /// <summary>
        /// Waits until queue is finished work.
        /// </summary>
        /// <returns></returns>
        Task WaitAsync();
    }
}
