using System;

namespace SkyWire.Reporting.Pipelines.Pos.Models
{
    public class TenderType
    {
        public Guid Id { get; set; }
        public string Name { get; set; }
        public string ConfigurationName { get; set; }
        public bool IsVoid { get; set; }
        public PriceLevel PriceLevel { get; set; }
        public Guid? TenderId { get; set; }
        public virtual Tender Tender { get; set; }
    }
}