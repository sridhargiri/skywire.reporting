using System;

namespace SkyWire.Reporting.Pipelines.Pos.Models
{
    public class ProductEvent
    {
        public Guid Id { get; set; }
        public string GroupName { get; set; }
        public decimal Cost { get; set; }
        public bool IsForcedModifier { get; set; }
        public bool IsExceptionModifier { get; set; }
        public string Tags { get; set; }
    }
}
