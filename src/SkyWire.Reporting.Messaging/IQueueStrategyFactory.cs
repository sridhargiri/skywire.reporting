using System.Collections.Generic;

namespace SkyWire.Reporting.Messaging
{
    public interface IQueueStrategyFactory
    {
        IQueueStrategy Create(string name);
        IEnumerable<IQueueStrategy> CreateAll();
    }
}
