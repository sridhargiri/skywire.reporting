using System;

namespace SkyWire.Reporting.Pipelines.Pos.Models
{
    public class DiscountEvent
    {
        public Guid Id { get; set; }
        public string PriceLevelName { get; set; }
        public bool IsPercentage { get; set; }
    }
}
