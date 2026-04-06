using System;

namespace SkyWire.Reporting.Pipelines.Pos.Models
{
    public class NoSaleEvent
    {
        public Guid UserId { get; set; }

        public string UserName { get; set; }

        public string FirstName { get; set; }

        public string LastName { get; set; }

        public Guid AuthorizedByUserId { get; set; }

        public string AuthorizedByUserName { get; set; }

        public string AuthorizedByFirstName { get; set; }

        public string AuthorizedByLastName { get; set; }

        public DateTime CreatedDateTime { get; set; }

        public DateTime LocalCreatedDateTime { get; set; }

        public DateTime BusinessDate { get; set; }

        public Guid TerminalId { get; set; }

        public string TerminalName { get; set; }

        public string DrawerName { get; set; }

        public Guid ProfitCenterId { get; set; }

        public string ProfitCenterName { get; set; }

        public Guid PropertyId { get; set; }

        public string PropertyName { get; set; }

        public string TimeZone { get; set; }

        public Guid EnterpriseId { get; set; }

        public string EnterpriseName { get; set; }

        public decimal Amount { get; set; }
    }
}
