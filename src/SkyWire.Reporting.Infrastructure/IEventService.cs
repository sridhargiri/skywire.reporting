using System.Collections.Generic;
using System.Threading.Tasks;

namespace SkyWire.Reporting.Infrastructure
{
    public interface IEventService
    {
        Task AddAllAsync(IEnumerable<AuditEvent> auditEvent);
    }
}
