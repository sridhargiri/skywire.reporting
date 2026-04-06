using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;
using System.Linq;
namespace SkyWire.Reporting.Pipelines.Pos.Models
{
    public class Sale
    {
        public Sale()
        {
            this.TaxConfigurationClones = new Collection<TaxConfigurationClone>();
            this.DiscountClones = new Collection<DiscountClone>();
            this.AutoGratuityClones = new List<AutoGratuityClone>();
            this.SurchargeConfigurationClones = new Collection<SurchargeConfigurationClone>();
        }

        public bool CountsAsSalesRevenue { get; set; }
        public decimal MenuPrice { get; set; }
        public decimal OriginalPrice { get; set; }
        public bool IsForcedModifier { get; set; }
        public string ProductName { get; set; }
        public bool IsForcedProduct { get; set; }
        public int OwningSeatNumber { get; set; }
        public int OwningCheckNumber { get; set; }
        public bool IsDeleted { get; set; }
        public bool IsSeeServer { get; set; }
        public bool IsExceptionModifier { get; set; }
        public string Sku { get; set; }
        public Guid UserId { get; set; }
        public decimal CountOrdered { get; set; }
        public Guid ProfitCenterId { get; set; }
        public Guid DaypartId { get; set; }
        public Guid RevenueTypeId { get; set; }
        public Guid? PriceLevelId { get; set; }
        public virtual PriceLevel PriceLevel { get; set; }
        public Guid ProductId { get; set; }
        public string RevenueTypeName { get; set; }
        public string Notes { get; set; }
        public Guid OrderId { get; set; }
        public Guid TerminalId { get; set; }
        public Guid? ParentSaleWhenModSaleId { get; set; }
        public Guid? ImmediateParentSaleId { get; set; }
        public virtual ICollection<TaxConfigurationClone> TaxConfigurationClones { get; set; }
        public virtual ICollection<SurchargeConfigurationClone> SurchargeConfigurationClones { get; set; }
        public virtual ICollection<DiscountClone> DiscountClones { get; set; }
        public virtual ICollection<AutoGratuityClone> AutoGratuityClones { get; set; }
        public Guid Id { get; set; }
        public string Name { get; set; }
        public string ExtendedData { get; set; }
        public DateTime LastOrderedDateTime { get; set; }
        public bool IsGiftCardSale { get; set; }
        public Guid? SplitGroupId { get; set; }
        public DateTime? CustomerDateOfBirth { get; set; }

        public DateTime UtcFirstOrderedDateTime { get; set; }

        public DateTime UtcLastOrderedDateTime { get; set; }
    }
}