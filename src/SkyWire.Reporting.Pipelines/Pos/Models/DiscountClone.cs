using System;

namespace SkyWire.Reporting.Pipelines.Pos.Models
{
    public class DiscountClone
    {
        public DiscountType TypeOfDiscount { get; set; }
        public decimal Rate { get; set; }
        public decimal CorrectedAmount { get; set; }
        public bool IsCorrected { get; set; }
        public Guid AuthorizedById { get; set; }
        public Guid SaleOwnerId { get; set; }
        public string Explanation { get; set; }
        public string GLCode { get; set; }
        public Guid Id { get; set; }
        public string Name { get; set; }
        public DateTime CreatedDate { get; set; }
        public string ExternalId { get; set; }
        public decimal FlatFee { get; set; }
        public bool ApplyToGrossPrice { get; set; }
        public bool IsDeleted { get; set; }
        public Guid? ParentDiscountId { get; set; }

        public DateTime UtcCreatedDate { get; set; }
    }
}