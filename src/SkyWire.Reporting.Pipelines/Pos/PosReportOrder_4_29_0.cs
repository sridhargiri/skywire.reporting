using SkyWire.Reporting.Common;
using SkyWire.Reporting.Pipelines.Pos.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace SkyWire.Reporting.Pipelines.Pos
{
    public class PosReportOrder_4_29_0 : PosReportOrder_4_26_1
    {
        public override string Version => "4.29.0";

        public override Task<IEnumerable<ReportOrder>> TransformAsync(IEnumerable<AuditEvent> auditEvents) =>
            Task.FromResult(auditEvents
                .Select(a => a.Data.FromJson<OrderEvent>())
                .Select(o => this.TransformReportOrder(o)));

        protected override ReportOrder TransformReportOrder(OrderEvent orderEvent)
        {
            var reportOrder = base.TransformReportOrder(orderEvent);

            foreach (var check in reportOrder.Checks)
                check.IsRefund = orderEvent.IsRefund;

            return reportOrder;
        }
    }
}
