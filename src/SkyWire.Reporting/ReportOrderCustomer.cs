using System;
using System.Collections.Generic;

namespace SkyWire.Reporting
{
    public class ReportOrderCustomer
    {
        public Guid Id { get; set; }
        public bool IsDeleted { get; set; }
        public ReportDateTime DateTime { get; set; }
        public string AccountId { get; set; }
        public Guid PluginId { get; set; }
        public Guid OrderId { get; set; }
        public string Name { get; set; }
    }
}
