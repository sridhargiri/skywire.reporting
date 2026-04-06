namespace SkyWire.Reporting
{
    public abstract class ReportData 
    {
        public ConfigurationApplication Application { get; set; }
        public ConfigurationUser AuthorizedBy { get; set; }
        public string Id { get; set; }
        public string Name { get; set; }
        public ConfigurationRevenueCenter RevenueCenter { get; set; }
        public ConfigurationTerminal Terminal { get; set; }
        public ConfigurationUser User { get; set; }
        public ReportDateTime DateTime { get; set; }
    }
}
