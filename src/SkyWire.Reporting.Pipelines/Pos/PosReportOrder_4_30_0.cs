using SkyWire.Reporting.Common;
using SkyWire.Reporting.Pipelines.Pos.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace SkyWire.Reporting.Pipelines.Pos
{
    public class PosReportOrder_4_30_0 : PosReportOrder_4_29_0
    {
        public override string Version => "4.30.0";

        public override Task<IEnumerable<ReportOrder>> TransformAsync(IEnumerable<AuditEvent> auditEvents) =>
            Task.FromResult(auditEvents
                .Select(a => a.Data.FromJson<OrderEvent>())
                .Select(o => this.TransformReportOrder(o)));

        protected override ReportOrder TransformReportOrder(OrderEvent orderEvent)
        {
            var order = orderEvent.Order;
            var reportOrder = base.TransformReportOrder(orderEvent);

            foreach (var check in reportOrder.Checks)
            {
                foreach (var payment in check.Payments)
                {
                    var transaction = order.Transactions.First(t => t.Id == Guid.Parse(payment.Id));
                    var cardType = transaction.TransactionResponses
                        .OrderByDescending(tr => tr.CreatedDate)
                        .FirstOrDefault(tr => !string.IsNullOrEmpty(tr.CardType))?.CardType;

                    var accountNumber = transaction.TransactionResponses
                        .OrderByDescending(tr => tr.CreatedDate)
                        .FirstOrDefault(tr => !string.IsNullOrEmpty(tr.AccountNumber))?.AccountNumber;

                    if (!string.IsNullOrEmpty(cardType))
                        payment.TenderArbDisplayName = cardType;

                    if (!string.IsNullOrEmpty(accountNumber))
                        payment.CardNumber = accountNumber;
                }
            }

            return reportOrder;
        }
    }
}
