using System.Collections.Generic;
using System.Threading.Tasks;

namespace SkyWire.Reporting.Transformations
{
    public interface ITransformationFactory
    {
        Task<IEnumerable<T>> CreateTranformationAsync<T>(IEnumerable<AuditEvent> auditEvents);
    }
}
