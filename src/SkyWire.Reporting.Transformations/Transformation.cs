using System;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace SkyWire.Reporting.Transformations
{
    public abstract class Transformation<T> : ITransformation
        where T : class
    {
        public Type Type => typeof(T);

        public abstract string ApplicationName { get; }

        public abstract string Version { get; }

        public abstract Task<IEnumerable<T>> TransformAsync(IEnumerable<AuditEvent> auditEvents);

        async Task<IEnumerable<object>> ITransformation.TransformAsync(IEnumerable<AuditEvent> auditEvents) =>
            await this.TransformAsync(auditEvents);
    }
}
