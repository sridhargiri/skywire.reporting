using System;

namespace SkyWire.Reporting
{
    public class ConfigurationRevenueCenter
    {
        public string Id { get; set; }
        public string Name { get; set; }
        public ConfigurationSite Site { get; set; }
        public string ProfitCenterGL { get; set; }
    }
}
