using SkyWire.Reporting.Common;
using SkyWire.Reporting.Pipelines.Pos.Models;
using SkyWire.Reporting.Transformations;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace SkyWire.Reporting.Pipelines.Pos
{
    public class PosReportMergeOrder_4_26_0 : Transformation<ReportMergeOrder>
    {
        public override string ApplicationName => PosConstants.APPLICATION_NAME;

        public override string Version => "4.26.0";

        public override Task<IEnumerable<ReportMergeOrder>> TransformAsync(IEnumerable<AuditEvent> auditEvents) =>
            Task.FromResult(auditEvents
                .Select(a =>
                {
                    var mergeOrderEvent = a.Data.FromJson<MergeOrderEvent>();

                    return this.TransformReportMergeOrder(mergeOrderEvent);
                }));

        protected virtual ReportMergeOrder TransformReportMergeOrder(MergeOrderEvent orderEvent) =>
            new ReportMergeOrder
            {
                RemovedOrderId = orderEvent.RemovedOrderId.ToString(),
            };
    }
}
