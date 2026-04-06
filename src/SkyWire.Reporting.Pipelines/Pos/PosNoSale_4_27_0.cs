using log4net;
using SkyWire.Reporting.Common;
using SkyWire.Reporting.Pipelines.Pos.Models;
using SkyWire.Reporting.Transformations;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace SkyWire.Reporting.Pipelines.Pos
{
    public class PosNoSale_4_27_0 : Transformation<ReportNoSale>
    {
        public override string ApplicationName => PosConstants.APPLICATION_NAME;

        public override string Version => "4.27.0";

        public override Task<IEnumerable<ReportNoSale>> TransformAsync(IEnumerable<AuditEvent> auditEvents) =>
            Task.FromResult(auditEvents
                .Select(a => a.Data.FromJson<NoSaleEvent>())
                .Select(e => this.TransformReportNoSale(e)));

        protected ReportNoSale TransformReportNoSale(NoSaleEvent noSaleEvent)
        {
            var revenueCenter = new ConfigurationRevenueCenter
            {
                Id = noSaleEvent.ProfitCenterId.ToString(),
                Name = noSaleEvent.ProfitCenterName,
                Site = new ConfigurationSite
                {
                    Id = noSaleEvent.PropertyId.ToString(),
                    Name = noSaleEvent.PropertyName,
                    TimeZone = noSaleEvent.TimeZone,
                    Enterprise = new ConfigurationEnterprise
                    {
                        Id = noSaleEvent.EnterpriseId.ToString(),
                        Name = noSaleEvent.EnterpriseName,
                    },
                },
            };

            var terminal = new ConfigurationTerminal
            {
                Id = noSaleEvent.TerminalId.ToString(),
                Name = noSaleEvent.TerminalName,
            };

            var application = new ConfigurationApplication
            {
                Id = PosConstants.APPLICATION_ID,
                Name = PosConstants.APPLICATION_NAME,
            };

            return new ReportNoSale
            {
                Application = application,
                AuthorizedBy = new ConfigurationUser
                {
                    Id = noSaleEvent.AuthorizedByUserId.ToString(),
                    FirstName = noSaleEvent.AuthorizedByFirstName,
                    LastName = noSaleEvent.AuthorizedByLastName,
                    UserName = noSaleEvent.AuthorizedByUserName,
                },
                CreatedDateTime = new ReportDateTime
                {
                    BusinessDate = noSaleEvent.BusinessDate,
                    CreatedDateTime = noSaleEvent.CreatedDateTime,
                    LocalCreatedDateTime = noSaleEvent.LocalCreatedDateTime,
                },
                Name = ReportNoSaleNames.NO_SALE,
                ActionType = ReportNoSaleActionType.NoSale,
                DrawerName = noSaleEvent.DrawerName ?? "Unknown",
                Amount = 0.00m,
                Id = Guid.NewGuid().ToString(),
                RevenueCenter = revenueCenter,
                Terminal = terminal,
                User = new ConfigurationUser
                {
                    Id = noSaleEvent.UserId.ToString(),
                    FirstName = noSaleEvent.FirstName,
                    LastName = noSaleEvent.LastName,
                    UserName = noSaleEvent.UserName,
                },
                TimeZone = noSaleEvent.TimeZone,
            };
        }
    }
}
