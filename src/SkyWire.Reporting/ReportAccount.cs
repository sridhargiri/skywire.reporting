using System;

namespace SkyWire.Reporting
{
    public class ReportAccount
    {
        public ConfigurationApplication Application { get; set; }
        public string Id { get; set; }
        public decimal Balance { get; set; }
        public string DisplayName { get; set; }
        public string FirstName { get; set; }
        public string LastName { get; set; }
        public string Number { get; set; }
        public ConfigurationRevenueCenter RevenueCenter { get; set; }
        public ConfigurationTerminal Terminal { get; set; }
        public ReportDateTime DateTime { get; set; }
        public ReportAccountType AccountType { get; set; }
    }
}
