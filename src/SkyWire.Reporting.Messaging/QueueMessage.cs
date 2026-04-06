using System;

namespace SkyWire.Reporting.Messaging
{
    /// <summary>
    /// Represents a message that may be added to a queue.
    /// </summary>
    public class QueueMessage
    {
        /// <summary>
        /// Gets or sets the number of attempts the message was processed.
        /// </summary>
        public int AttemptCount { get; set; }

        /// <summary>
        /// Gets or sets the content of the message.
        /// </summary>
        public string Content { get; set; }

        private ulong _deliveryTag { get; set; }

        private Action<ulong,bool> _basicAckCallback { get; set; }
        private Action<ulong, bool> _basicRejectCallback { get; set; }

        public void SetupAckMessage(Action<ulong,bool> basicAckCallback, Action<ulong, bool> basicRejectCallback, ulong deliveryTag)
		{
            _basicRejectCallback = basicRejectCallback;
            _basicAckCallback = basicAckCallback;
            _deliveryTag = deliveryTag;

        }
        public void BasicAckMessage(bool multiple)
		{
            if(_basicAckCallback != null)
			{
                _basicAckCallback(this._deliveryTag, multiple);
            }
		}

        public void BasicRejectMessage(bool requeue)
        {
            if (_basicAckCallback != null)
            {
                _basicRejectCallback(this._deliveryTag, requeue);
            }
        }
    }
}
