using SkyWire.Reporting.Common;
using SkyWire.Reporting.Pipelines.Pos.Models;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace SkyWire.Reporting.Pipelines.Pos
{
    public class PosReportOrder_4_26_0 : PosReportOrder_4_25_0
    {
        public override string Version => "4.26.0";

        public override Task<IEnumerable<ReportOrder>> TransformAsync(IEnumerable<AuditEvent> auditEvents) =>
            Task.FromResult(auditEvents
                .Select(a => a.Data.FromJson<OrderEvent>())
                .Select(o => this.TransformReportOrder(o)));

        protected override ReportOrder TransformReportOrder(OrderEvent orderEvent)
        {
            var reportOrder = base.TransformReportOrder(orderEvent);
            reportOrder.DateTime.CreatedDateTime = orderEvent.Order.UtcCreatedDate;

            foreach (var check in reportOrder.Checks)
            {
                check.ClosedDateTime = orderEvent.Order.UtcClosedDateStamp ?? orderEvent.Order.ClosedDateStamp;
                check.OpenDateTime = orderEvent.Order.UtcOpenDateStamp;

                foreach (var payment in check.Payments)
                    payment.DateTime.CreatedDateTime = orderEvent.Order.Transactions.Single(t => t.Id.ToString() == payment.Id).UtcLastModifiedDateStamp;

                foreach (var sale in check.Sales)
                {
                    sale.DateTime.CreatedDateTime = orderEvent.Order.Sales.Single(s => s.Id.ToString() == sale.Id).UtcLastOrderedDateTime;

                    foreach (var autoGratuity in sale.Gratuities)
                        autoGratuity.DateTime.CreatedDateTime = orderEvent.Order.Sales
                            .SelectMany(s => s.AutoGratuityClones)
                            .Single(a => a.Id.ToString() == autoGratuity.Id).UtcCreatedDate;

                    foreach (var discount in sale.Discounts)
                        discount.DateTime.CreatedDateTime = orderEvent.Order.Sales
                            .SelectMany(s => s.DiscountClones)
                            .Single(a => a.Id.ToString() == discount.Id).UtcCreatedDate;

                    foreach (var serviceCharge in sale.ServiceCharges)
                        serviceCharge.DateTime.CreatedDateTime = sale.DateTime.CreatedDateTime;

                    foreach (var tax in sale.Taxes)
                        tax.DateTime.CreatedDateTime = sale.DateTime.CreatedDateTime;
                }
            }

            return reportOrder;
        }
    }
}
