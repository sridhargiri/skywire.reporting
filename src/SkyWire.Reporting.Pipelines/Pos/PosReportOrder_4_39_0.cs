using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using SkyWire.Reporting.Common;
using SkyWire.Reporting.Pipelines.Pos.Models;

namespace SkyWire.Reporting.Pipelines.Pos
{
    public class PosReportOrder_4_39_0 : PosReportOrder_4_30_0
    {
        public override string Version => "4.39.0";

        public override Task<IEnumerable<ReportOrder>> TransformAsync(IEnumerable<AuditEvent> auditEvents) =>
            Task.FromResult(auditEvents
                .Select(a => a.Data.FromJson<OrderEvent>())
                .Select(o => this.TransformReportOrder(o)));

        protected override ReportOrder TransformReportOrder(OrderEvent orderEvent)
        {
            var order = orderEvent.Order;
            var reportOrder = base.TransformReportOrder(orderEvent);
            
            var saleServiceChargeCloneIds = order.Sales
                .SelectMany(s => s.SurchargeConfigurationClones
                .Select(scc => scc.Id));

            // PosReportOrder_4_25_0 already handles sale level service charge clones properly
            var checkLevelServiceChargeClones = order.ServiceChargeClones
                .Where(scc => !saleServiceChargeCloneIds.Contains(scc.Id))
                .ToList();
            
            // Create ReportServiceCharge for check level service charges
            var reportServiceCharges = base.GetReportServiceCharges(
                orderEvent,
                checkLevelServiceChargeClones,
                order.UserId);

            var serviceChargeClonesByCheckNumber = reportServiceCharges
                .GroupBy(sc => sc.CheckNumber)
                .ToList();

            // Add check level report service charges to the check
            foreach (var serviceChargeCloneGroup in serviceChargeClonesByCheckNumber)
            {
                var check = reportOrder.Checks.First(c => c.Number == serviceChargeCloneGroup.Key);

                check.ServiceCharges = serviceChargeCloneGroup.ToList();
            }
            
            return reportOrder;
        } 
    }
}