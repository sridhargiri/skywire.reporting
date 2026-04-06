using SkyWire.Reporting.Common;
using SkyWire.Reporting.Pipelines.Pos.Models;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace SkyWire.Reporting.Pipelines.Pos
{
    public class PosNoSale_4_29_0 : PosNoSale_4_27_0
    {
        public override string Version => "4.29.0";

        public override Task<IEnumerable<ReportNoSale>> TransformAsync(IEnumerable<AuditEvent> auditEvents) =>
            Task.FromResult(auditEvents
                .Select(a => new
                {
                    Action = a.Action,
                    Event = a.Data.FromJson<NoSaleEvent>(),
                })
                .Select(e => this.TransformReportNoSale(e.Event, e.Action)));

        protected virtual ReportNoSale TransformReportNoSale(NoSaleEvent noSaleEvent, string action)
        {
            var reportNoSale = base.TransformReportNoSale(noSaleEvent);

            reportNoSale.ActionType =
                action == Actions.NO_SALE ? ReportNoSaleActionType.NoSale :
                action == Actions.PAY_IN ? ReportNoSaleActionType.PayIn :
                action == Actions.PAY_OUT ? ReportNoSaleActionType.PayOut :
                action == Actions.CLAIM_DRAWER ? ReportNoSaleActionType.Claim :
                action == Actions.RELEASE_DRAWER ? ReportNoSaleActionType.Release :
                ReportNoSaleActionType.None;

            reportNoSale.Name =
                action == Actions.NO_SALE ? ReportNoSaleNames.NO_SALE :
                action == Actions.PAY_IN ? ReportNoSaleNames.PAY_IN :
                action == Actions.PAY_OUT ? ReportNoSaleNames.PAY_OUT :
                action == Actions.CLAIM_DRAWER ? string.Format(ReportNoSaleNames.CLAIM_DRAWER, reportNoSale.DrawerName) :
                action == Actions.RELEASE_DRAWER ? string.Format(ReportNoSaleNames.RELEASE_DRAWER, reportNoSale.DrawerName) :
                ReportNoSaleNames.NONE;

            reportNoSale.Amount = noSaleEvent.Amount;

            return reportNoSale;
        }
    }
}
