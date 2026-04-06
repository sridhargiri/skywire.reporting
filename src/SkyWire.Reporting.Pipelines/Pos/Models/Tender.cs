using System;

namespace SkyWire.Reporting.Pipelines.Pos.Models
{
    public class Tender
    {
        public Guid Id { get; set; }
        public Guid? PluginId { get; set; }
        public string Name { get; set; }
        public string DisplayName { get; set; }
        public BuiltInTenderType BuiltInTenderType { get; set; }
        public PaymentType PaymentType { get; set; }
        public virtual Plugin Plugin { get; set; }
    }
}
