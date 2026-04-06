namespace SkyWire.Reporting
{
    public class StagedTimePunch
    {
        public ConfigurationApplication Application { get; set; }
        public ConfigurationRevenueCenter RevenueCenter { get; set; }
        public string Id { get; set; }
        public ConfigurationUser User { get; set; }
        public ReportDateTime CreatedDateTime { get; set; }
        public string Role { get; set; }
        public ConfigurationTerminal Terminal { get; set; }
    }
}
