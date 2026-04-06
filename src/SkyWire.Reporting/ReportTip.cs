namespace SkyWire.Reporting
{
    public class ReportTip 
    {
        public string Id { get; set; }
        public string Name { get; set; }
        public ConfigurationUser OwnerUser { get; set; }
        public ConfigurationUser AffectedUser { get; set; }
        public ConfigurationUser AuthorizedBy { get; set; }
        public decimal Amount { get; set; }
        public ReportTipType TipType { get; set; }
        public ReportTipStatus TipStatus { get; set; }
        public ConfigurationRevenueCenter RevenueCenter { get; set; }
        public ConfigurationApplication Application { get; set; }
        public ConfigurationTerminal Terminal { get; set; }
        public ReportDateTime DateTime { get; set; }
    }
}
