using System;
using System.Threading.Tasks;

namespace SkyWire.Reporting.Messaging
{
    /// <summary>
    /// Represents a listener for messages coming from an external source.
    /// </summary>
    public interface IMessageListener : IDisposable
    {
        /// <summary>
        /// Starts listening for messages.
        /// </summary>
        /// <returns><see cref="Task"/>.</returns>
        Task StartAsync();

        /// <summary>
        /// Stops listening for messages.
        /// </summary>
        /// <returns><see cref="Task"/>.</returns>
        Task StopAsync();

        /// <summary>
        /// Leaves an active connection but pauses listening for messages.
        /// </summary>
        /// <returns><see cref="Task"/>.</returns>
        Task PauseAsync();

        /// <summary>
        /// When the connection is active, resumes listening for messages.
        /// </summary>
        /// <returns><see cref="Task"/>.</returns>
        Task ResumeAsync();
    }
}
