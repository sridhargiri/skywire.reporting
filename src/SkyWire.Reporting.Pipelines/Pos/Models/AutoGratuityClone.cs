using System;

namespace SkyWire.Reporting.Pipelines.Pos.Models
{
    public class AutoGratuityClone
    {
        public bool ApplyToGrossPrice { get; set; }
        public decimal Rate { get; set; }
        public decimal CorrectedAmount { get; set; }
        public bool IsFlatFee { get; set; }
        public decimal Fee { get; set; }
        public bool IsCorrected { get; set; }
        public Guid Id { get; set; }
        public string Name { get; set; }
        public bool IsManual { get; set; }
        public DateTime CreatedDate { get; set; }
        public bool IsDeleted { get; set; }

        public DateTime UtcCreatedDate { get; set; }
    }
}