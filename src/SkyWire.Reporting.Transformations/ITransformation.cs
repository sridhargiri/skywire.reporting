using System;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace SkyWire.Reporting.Transformations
{
    public interface ITransformation
    {
        string ApplicationName { get; }

        string Version { get; }

        Type Type { get; }

        Task<IEnumerable<object>> TransformAsync(IEnumerable<AuditEvent> auditEvents);
    }

  

}
