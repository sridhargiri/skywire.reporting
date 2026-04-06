using System;
using System.Collections.Generic;

namespace SkyWire.Reporting
{
    public class ReportCheck
    {
        public ReportCheck()
        {
            this.Accounts = new List<ReportAccount>();
            this.Sales = new List<ReportSale>();
            this.Payments = new List<ReportPayment>();
            this.ServiceCharges = new List<ReportServiceCharge>();
        }

        public ConfigurationApplication Application { get; set; }
        public ConfigurationUser AuthorizedBy { get; set; }
        public string Id { get; set; }
        public int Count { get; set; }
        public string Daypart { get; set; }

        [Obsolete]
        public int GuestsCount { get; set; }

        public DateTime OpenDateTime { get; set; }
        public DateTime ClosedDateTime { get; set; }
        public DateTime LocalOpenDateTime { get; set; }
        public DateTime LocalClosedDateTime { get; set; }
        public DateTime BusinessDate { get; set; }
        public ConfigurationUser User { get; set; }
        public bool IsRefund { get; set; }
        public string RefundReason { get; set; }
        public string Memo { get; set; }
        public string Name { get; set; }
        public long Number { get; set; }
        public ConfigurationRevenueCenter RevenueCenter { get; set; }
        public ConfigurationTerminal Terminal { get; set; }
        public IEnumerable<ReportAccount> Accounts { get; set; }
        public IEnumerable<ReportSale> Sales { get; set; }
        public IEnumerable<ReportPayment> Payments { get; set; }
        public IEnumerable<ReportServiceCharge> ServiceCharges { get; set; }
        public int OrderType { get; set; }
        public ReportTerminalType TerminalType { get; set; }
    }
}
