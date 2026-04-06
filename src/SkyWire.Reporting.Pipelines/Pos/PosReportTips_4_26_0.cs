using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using SkyWire.Reporting.Common;
using SkyWire.Reporting.Pipelines.Pos.Models;
using SkyWire.Reporting.Transformations;

namespace SkyWire.Reporting.Pipelines.Pos
{
    public class PosReportTips_4_26_0 : Transformation<ReportTip>
    {
        public override string ApplicationName => PosConstants.APPLICATION_NAME;

        public override string Version => "4.26.0";

        public override Task<IEnumerable<ReportTip>> TransformAsync(IEnumerable<AuditEvent> auditEvents) =>
            Task.FromResult(auditEvents
                .Select(a => a.Data.FromJson<TipEvent>())
                .Select(t =>
                {
                    return new ReportTip
                    {
                        Id = t.Id.ToString(),
                        OwnerUser = new ConfigurationUser
                        {
                            Id = t.OwnerUser.Id.ToString(),
                            FirstName = t.OwnerUser.FirstName,
                            LastName = t.OwnerUser.LastName,
                            UserName = t.OwnerUser.UserName,
                        },
                        AffectedUser = new ConfigurationUser
                        {
                            Id = t.AffectedUser.Id.ToString(),
                            FirstName = t.AffectedUser.FirstName,
                            LastName = t.AffectedUser.LastName,
                            UserName = t.AffectedUser.UserName,
                        },
                        AuthorizedBy = new ConfigurationUser
                        {
                            Id = t.AuthorizedByUser.Id.ToString(),
                            FirstName = t.AuthorizedByUser.FirstName,
                            LastName = t.AuthorizedByUser.LastName,
                            UserName = t.AuthorizedByUser.UserName,
                        },
                        Amount = t.Amount,
                        TipType = (ReportTipType)t.TipType,
                        TipStatus = (ReportTipStatus)t.TipStatus,
                        Name = t.Name,
                        RevenueCenter = new ConfigurationRevenueCenter
                        {
                            Id = t.RevenueCenter.Id.ToString(),
                            Name = t.RevenueCenter.Name,
                            Site = new ConfigurationSite
                            {
                                Id = t.RevenueCenter.Site.Id.ToString(),
                                Name = t.RevenueCenter.Site.Name,
                                TimeZone = t.RevenueCenter.Site.TimeZone,
                                Enterprise = new ConfigurationEnterprise
                                {
                                    Id = t.RevenueCenter.Site.Enterprise.Id.ToString(),
                                    Name = t.RevenueCenter.Site.Enterprise.Name,
                                },
                                PropertyGL = t.RevenueCenter.Site.GeneralLedgerCode,
                            },
                            ProfitCenterGL = t.RevenueCenter.GeneralLedgerCode,
                        },
                        Terminal = new ConfigurationTerminal
                        {
                            Id = t.Terminal.Id.ToString(),
                            Name = t.Terminal.Name
                        },
                        DateTime = new ReportDateTime
                        {
                            BusinessDate = t.BusinessDate ?? t.LocalCreatedDateTime.GetBusinessDate(t.BusinessStartTime),
                            CreatedDateTime = t.CreatedDateTime,
                            LocalCreatedDateTime = t.LocalCreatedDateTime,
                        },
                        Application = new ConfigurationApplication
                        {
                            Id = t.ApplicationId,
                            Name = t.ApplicationName,
                        },
                    };
                }));
    }
}
