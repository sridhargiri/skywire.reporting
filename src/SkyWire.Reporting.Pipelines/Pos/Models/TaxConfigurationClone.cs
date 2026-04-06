using System;

namespace SkyWire.Reporting.Pipelines.Pos.Models
{
    public class TaxConfigurationClone
    {
        public bool IsFlatFee { get; set; }
        public decimal FlatFee { get; set; }
        public bool IsInclusiveTax { get; set; }
        public decimal Rate { get; set; }
        public decimal CorrectedAmount { get; set; }
        public bool IsCorrected { get; set; }
        public Guid Id { get; set; }
        public string Name { get; set; }
        public bool ApplyToGrossPrice { get; set; }
        public bool IsDeleted { get; set; }
    }
}