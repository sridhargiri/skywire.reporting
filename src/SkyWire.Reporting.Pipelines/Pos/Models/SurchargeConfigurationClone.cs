using System;

namespace SkyWire.Reporting.Pipelines.Pos.Models
{
    public class SurchargeConfigurationClone
    {
        public decimal Rate { get; set; }
        public decimal CorrectedAmount { get; set; }
        public bool IsFlatFee { get; set; }
        public decimal Fee { get; set; }
        public bool ApplyToGrossPrice { get; set; }
        public Guid AppliedByEmployeeId { get; set; }
        public bool IsCorrected { get; set; }
        public decimal TaxRate { get; set; }
        public decimal CorrectedTaxAmount { get; set; }
        public bool TaxIsCorrected { get; set; }
        public Guid Id { get; set; }
        public string Name { get; set; }
        public decimal FlatFee { get; set; }
        public bool IsDeleted { get; set; }
        public DateTime LocalAppliedDateTime { get; set; }
        public DateTime UtcAppliedDateTime { get; set; }
        public int CheckNumber { get; set; }
    }
}