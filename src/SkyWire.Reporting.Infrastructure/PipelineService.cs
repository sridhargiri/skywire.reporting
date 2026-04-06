using log4net;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace SkyWire.Reporting.Infrastructure
{
    public class PipelineService : IPipelineService
    {
        private static readonly ILog Log = LogManager.GetLogger(System.Reflection.MethodBase.GetCurrentMethod().DeclaringType);

        private readonly IEnumerable<IPipeline> _pipelines;

        public PipelineService(IEnumerable<IPipeline> pipelines)
        {
            _pipelines = pipelines;
        }

        public async Task ExecuteAsync(IEnumerable<AuditEvent> auditEvents)
        {
            var pipelines = _pipelines
                .Where(p => auditEvents
                    .Select(a => a.Action)
                    .Contains(p.Action));

            foreach(var pipeline in pipelines)
            {
                try
                {
                    await pipeline.ExecuteAsync(auditEvents
                        .Where(a => a.Action.Equals(pipeline.Action))
                        .OrderBy(a => a.CreatedDateTime));

                }
                catch(Exception exception)
                {
                    Log.Error(string.Format(Properties.Resources.PIPELINE_GENERIC_ERROR, pipeline.Action));
                    Log.Error(exception);
                    throw;
                }
            }
        }
    }
}
