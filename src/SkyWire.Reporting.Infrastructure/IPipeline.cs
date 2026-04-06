using System.Collections.Generic;
using System.Threading.Tasks;

namespace SkyWire.Reporting.Infrastructure
{
    public interface IPipeline
    {
        string Action { get; }

        Task ExecuteAsync(IEnumerable<AuditEvent> auditEvents);
    }
}
