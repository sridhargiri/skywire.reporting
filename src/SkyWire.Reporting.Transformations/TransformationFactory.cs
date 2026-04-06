using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace SkyWire.Reporting.Transformations
{
    public class TransformationFactory : ITransformationFactory
    {
        private readonly IEnumerable<ITransformation> _transformations;

        public TransformationFactory(IEnumerable<ITransformation> transformations)
        {
            _transformations = transformations;
        }

        public async Task<IEnumerable<T>> CreateTranformationAsync<T>(IEnumerable<AuditEvent> auditEvents) =>
            (await Task.WhenAll(auditEvents
                .GroupBy(a => new { a.ApplicationName, a.Version })
                .Select(async g => await _transformations
                    .OrderByDescending(t => new Version(t.Version))
                    .First(t => t.Type == typeof(T) &&
                                t.ApplicationName == g.Key.ApplicationName
#if !DEBUG
                                && new Version(t.Version) <= new Version(g.Key.Version))
#else
                        )
#endif
                    .TransformAsync(g))))
                .SelectMany(t => t)
                .Cast<T>()
                .ToList();
    }
}
