using System;
using System.Linq;

namespace SkyWire.Reporting
{
    public static class ReportingCalculations
    {
        public static decimal AllGratuityTotals(this ReportCheck reportCheck) =>
            reportCheck.AutoGratuitiesTotal() +
            reportCheck.ManualGratuitiesTotal();

        public static decimal AllTaxTotals(this ReportCheck reportCheck) =>
            reportCheck.ProductExclusiveTaxesTotal() +
            reportCheck.ProductInclusiveTaxesTotal() +
            reportCheck.ServiceChargeExclusiveTaxesTotal() +
            reportCheck.ServiceChargeInclusiveTaxesTotal();

        public static decimal AllTaxesCount(this ReportCheck reportCheck) =>
            reportCheck.ProductExclusiveTaxesCount() +
            reportCheck.ProductInclusiveTaxesCount() +
            reportCheck.ServiceChargeExlusiveTaxesCount() +
            reportCheck.ServiceChargeInclusiveTaxesCount();

        public static int AutoGratuitiesCount(this ReportCheck reportCheck) =>
            reportCheck.Sales
                .Where(s => s.SaleStatus == ReportSaleStatus.None)
                .Sum(s => s.Gratuities
                    .Where(g => g.GratuityType == ReportGratuityType.Auto)
                    .Sum(g => g.Quantity));

        public static decimal AutoGratuitiesTotal(this ReportCheck reportCheck) =>
            reportCheck.Sales
                .Where(s => s.SaleStatus == ReportSaleStatus.None)
                .Sum(s => s.Gratuities
                    .Where(g => g.GratuityType == ReportGratuityType.Auto)
                .Sum(g => g.Quantity * g.Amount));

        public static int CompsCount(this ReportCheck reportCheck) =>
            reportCheck.Sales
                .Where(s => s.SaleStatus == ReportSaleStatus.Comped)
                .Sum(s => (int)Math.Ceiling(s.Quantity));

        public static decimal CompsTotal(this ReportCheck reportCheck) =>
            reportCheck.Sales
                .Where(s => s.SaleStatus == ReportSaleStatus.Comped)
                .Sum(s => s.Amount * s.Quantity);

        public static int DiscountsCount(this ReportCheck reportCheck) =>
            reportCheck.Sales
                .Where(s => s.SaleStatus == ReportSaleStatus.None)
                .Sum(s => (int)(Math.Ceiling(s.Quantity) * s.Discounts.Sum(d => d.Quantity)));

        public static decimal DiscountsTotal(this ReportCheck reportCheck) =>
            reportCheck.Sales
                .Where(s => s.SaleStatus == ReportSaleStatus.None)
                .Sum(s => s.Discounts.Sum(d => d.Amount * d.Quantity));

        public static int ProductExclusiveTaxesCount(this ReportCheck reportCheck) =>
            reportCheck.Sales
                .Where(s => s.SaleStatus == ReportSaleStatus.None)
                .Sum(s => s.Taxes
                    .Where(t => t.TaxType == ReportTaxType.Exclusive &&
                                t.TaxSource == ReportTaxSource.Product)
                    .Sum(t => t.Quantity));

        public static decimal ProductExclusiveTaxesTotal(this ReportCheck reportCheck) =>
            reportCheck.Sales
                .Where(s => s.SaleStatus == ReportSaleStatus.None)
                .Sum(s => s.Taxes
                    .Where(t => t.TaxType == ReportTaxType.Exclusive &&
                                t.TaxSource == ReportTaxSource.Product)
                    .Sum(t => t.Quantity * t.Amount));

        public static decimal GrossSalesTotal(this ReportCheck reportCheck) =>
            reportCheck.Sales.Sum(s => s.GrossSales());

        public static int ProductInclusiveTaxesCount(this ReportCheck reportCheck) =>
            reportCheck.Sales
                .Where(s => s.SaleStatus == ReportSaleStatus.None)
                .Sum(s => s.Taxes
                    .Where(t => t.TaxType == ReportTaxType.Inclusive &&
                                t.TaxSource == ReportTaxSource.Product)
                    .Sum(t => t.Quantity));

        public static decimal ProductInclusiveTaxesTotal(this ReportCheck reportCheck) =>
            reportCheck.Sales
                .Where(s => s.SaleStatus == ReportSaleStatus.None)
                .Sum(s => s.Taxes
                    .Where(t => t.TaxType == ReportTaxType.Inclusive &&
                                t.TaxSource == ReportTaxSource.Product)
                    .Sum(t => t.Quantity * t.Amount));

        public static decimal IsNonSalesRevenueTotal(this ReportCheck reportCheck) =>
            reportCheck.Sales
                .Where(s => s.IsNonSalesRevenue &&
                            s.SaleStatus == ReportSaleStatus.None)
                .Sum(s => s.Quantity * s.Amount);

        public static int ManualGratuitiesCount(this ReportCheck reportCheck) =>
            reportCheck.Sales
                .Where(s => s.SaleStatus == ReportSaleStatus.None)
                .Sum(s => s.Gratuities
                    .Where(g => g.GratuityType == ReportGratuityType.Manual)
                    .Sum(g => g.Quantity));

        public static decimal ManualGratuitiesTotal(this ReportCheck reportCheck) =>
            reportCheck.Sales
                .Where(s => s.SaleStatus == ReportSaleStatus.None)
                .Sum(s => s.Gratuities
                    .Where(g => g.GratuityType == ReportGratuityType.Manual)
                    .Sum(g => g.Quantity * g.Amount));

        public static decimal NetSalesTotal(this ReportCheck reportCheck) =>
            reportCheck.Sales.Sum(s => s.NetSales());

        public static decimal PaymentsTotal(this ReportCheck reportCheck) =>
            reportCheck.Payments
                .Where(p => p.PaymentStatus == ReportPaymentStatus.Charged)
                .Sum(p => p.Amount);

        public static decimal SalesCount(this ReportCheck reportCheck) =>
            reportCheck.Sales.Sum(s => s.Quantity);

        public static int ServiceChargesCount(this ReportCheck reportCheck) =>
            // Sales service charges
            reportCheck.Sales
                .Where(s => s.SaleStatus == ReportSaleStatus.None)
                .Sum(s => s.ServiceCharges.Sum(sc => sc.Quantity)) +
            // Check service charges
            reportCheck.ServiceCharges.Sum(sc => sc.Quantity);

        public static decimal ServiceChargeTotals(this ReportCheck reportCheck) =>
            // Sales service charges
            reportCheck.Sales
                .Where(s => s.SaleStatus == ReportSaleStatus.None)
                .Sum(s => s.ServiceCharges.Sum(sc => sc.Quantity * sc.Amount)) +
            // Check service charges
            reportCheck.ServiceCharges.Sum(sc => sc.Quantity * sc.Amount);

        public static int ServiceChargeExlusiveTaxesCount(this ReportCheck reportCheck) =>
            // Sales service charges tax count
            reportCheck.Sales
                .Where(s => s.SaleStatus == ReportSaleStatus.None)
                .Sum(s => s.Taxes
                    .Where(t => t.TaxType == ReportTaxType.Exclusive &&
                                t.TaxSource == ReportTaxSource.ServiceCharge)
                    .Sum(t => t.Quantity)) +
            // Check service charges tax count
            reportCheck.ServiceCharges.Sum(sc => sc.Quantity);

        public static decimal ServiceChargeExclusiveTaxesTotal(this ReportCheck reportCheck) =>
            // Sales service charges tax amount
            reportCheck.Sales
                .Where(s => s.SaleStatus == ReportSaleStatus.None)
                .Sum(s => s.Taxes
                    .Where(t => t.TaxType == ReportTaxType.Exclusive &&
                                t.TaxSource == ReportTaxSource.ServiceCharge)
                    .Sum(t => t.Quantity * t.Amount)) +
            // Check service charges tax amount
            reportCheck.ServiceCharges.Sum(sc => sc.Quantity * sc.TaxAmount);

        // NOTE: At this time service charge tax amounts are always exclusive so this will always return zero
        public static int ServiceChargeInclusiveTaxesCount(this ReportCheck reportCheck) =>
            reportCheck.Sales
                .Where(s => s.SaleStatus == ReportSaleStatus.None)
                .Sum(s => s.Taxes
                    .Where(t => t.TaxType == ReportTaxType.Inclusive &&
                                t.TaxSource == ReportTaxSource.ServiceCharge)
                    .Sum(t => t.Quantity));

        // NOTE: At this time service charge tax amounts are always exclusive so this will always return zero
        public static decimal ServiceChargeInclusiveTaxesTotal(this ReportCheck reportCheck) =>
            reportCheck.Sales
                .Where(s => s.SaleStatus == ReportSaleStatus.None)
                .Sum(s => s.Taxes
                    .Where(t => t.TaxType == ReportTaxType.Inclusive &&
                                t.TaxSource == ReportTaxSource.ServiceCharge)
                    .Sum(t => t.Quantity * t.Amount));

        public static decimal TipsTotal(this ReportCheck reportCheck) =>
            reportCheck.Payments
                .Where(p => p.PaymentStatus == ReportPaymentStatus.Charged)
                .Sum(p => p.Tip);

        public static int VoidsCount(this ReportCheck reportCheck) =>
            reportCheck.Sales
                .Where(s => s.SaleStatus == ReportSaleStatus.Voided)
                .Sum(s => (int)Math.Ceiling(s.Quantity));

        public static decimal VoidsTotal(this ReportCheck reportCheck) =>
            reportCheck.Sales
                .Where(s => s.SaleStatus == ReportSaleStatus.Voided)
                .Sum(s => s.Quantity * s.Amount);

        public static decimal NetSales(this ReportSale reportSale) =>
            reportSale.SaleStatus == ReportSaleStatus.None
                ? ((reportSale.Quantity * reportSale.Amount) -
                   reportSale.Discounts.Sum(d => d.Quantity * d.Amount) -
                   reportSale.Taxes
                      .Where(t => t.TaxType == ReportTaxType.Inclusive)
                      .Sum(t => t.Quantity * t.Amount))
                : 0.00m;

        public static decimal GrossSales(this ReportSale reportSale) =>
           !reportSale.IsNonSalesRevenue &&
            reportSale.SaleStatus != ReportSaleStatus.Voided
                ? (reportSale.Quantity * reportSale.Amount) -
                   reportSale.Taxes
                       .Where(t => t.TaxType == ReportTaxType.Inclusive)
                       .Sum(t => t.Quantity * t.Amount)
                : 0.00m;
    }
}