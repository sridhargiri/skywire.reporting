using System;
using System.Collections.Generic;

namespace SkyWire.Reporting
{
    public class ReportSale
    {
        public ReportSale()
        {
            this.Gratuities = new List<ReportGratuity>();
            this.ServiceCharges = new List<ReportServiceCharge>();
            this.Discounts = new List<ReportDiscount>();
        }

        public string Id { get; set; }
        public decimal Amount { get; set; }
        public ConfigurationApplication Application { get; set; }
        public ConfigurationUser AuthorizedBy { get; set; }
        public decimal Quantity { get; set; }
        public decimal Cost { get; set; }
        public decimal OriginalAmount { get; set; }
        public string ProductGroupName { get; set; }
        public string ProductName { get; set; }
        public string RevenueTypeName { get; set; }
        public bool IsNonSalesRevenue { get; set; }
        public string Tags { get; set; }
        public Guid? ParentSaleIdWhenModifier { get; set; }
        public Guid? ImmediateParentSaleId { get; set; }
        public Guid? SplitGroupId { get; set; }
        public ConfigurationUser User { get; set; }
        public ReportDateTime DateTime { get; set; }
        public ConfigurationRevenueCenter RevenueCenter { get; set; }
        public ConfigurationTerminal Terminal { get; set; }
        public IEnumerable<ReportGratuity> Gratuities { get; set; }
        public IEnumerable<ReportServiceCharge> ServiceCharges { get; set; }
        public IEnumerable<ReportTax> Taxes { get; set; }
        public IEnumerable<ReportDiscount> Discounts { get; set; }
        public ReportSaleStatus SaleStatus { get; set; }
        public ReportSaleType SaleType { get; set; }
        public DateTime? CustomerDateOfBirth { get; set; }
        public string PriceLevelName { get; set; }
    }
}
