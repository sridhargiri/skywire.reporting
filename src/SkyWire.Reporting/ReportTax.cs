namespace SkyWire.Reporting
{
    public class ReportTax : ReportData
    {
        public decimal Amount { get; set; }
        public int Quantity { get; set; }
        public decimal Rate { get; set; }
        public bool IsPercentage { get; set; }
        public ReportTaxSource TaxSource { get; set; }
        public ReportTaxType TaxType { get; set; }
    }
}
