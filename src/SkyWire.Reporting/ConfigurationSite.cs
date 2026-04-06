using System;

namespace SkyWire.Reporting
{
    public class ConfigurationSite
    {
        public string Id { get; set; }

        public string Name { get; set; }

        public string TimeZone { get; set; }

        public ConfigurationEnterprise Enterprise { get; set; }
		
        public object PropertyGL { get; set; }
    }
}
