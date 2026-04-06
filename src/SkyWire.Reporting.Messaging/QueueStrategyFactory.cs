using System.Collections.Generic;
using System.Linq;

namespace SkyWire.Reporting.Messaging
{
    public class QueueStrategyFactory : IQueueStrategyFactory
    {
        private readonly IDictionary<string, IQueueStrategy> _queueStrategies;

        public QueueStrategyFactory(IEnumerable<IQueueStrategy> queueStrategies)
        {
            _queueStrategies = queueStrategies.ToDictionary(
                k => k.Name,
                v => v);
        }

        public IQueueStrategy Create(string name) =>
            _queueStrategies["skywire.event"];

        public IEnumerable<IQueueStrategy> CreateAll() => _queueStrategies.Select(k => k.Value);
    }
}
