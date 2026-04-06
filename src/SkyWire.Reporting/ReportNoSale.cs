namespace SkyWire.Reporting
{
    public class ReportNoSale
    {
        public string Id { get; set; }

        public string Name { get; set; }

        public ConfigurationApplication Application { get; set; }

        public ConfigurationRevenueCenter RevenueCenter { get; set; }

        public ConfigurationTerminal Terminal { get; set; }

        public ReportDateTime CreatedDateTime { get; set; }

        public ConfigurationUser AuthorizedBy { get; set; }

        public ConfigurationUser User { get; set; }

        public string TimeZone { get; set; }

        public string DrawerName { get; set; }

        public ReportNoSaleActionType ActionType { get; set; }

        public decimal Amount { get; set; }
    }
}