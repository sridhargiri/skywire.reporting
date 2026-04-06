using System.Collections.Generic;
using System.Threading.Tasks;

namespace SkyWire.Reporting.Infrastructure
{
    public interface IPipelineService
    {
        Task ExecuteAsync(IEnumerable<AuditEvent> auditEvents);
    }
}
