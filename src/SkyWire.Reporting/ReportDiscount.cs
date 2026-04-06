namespace SkyWire.Reporting
{
    public class ReportDiscount : ReportData
    {
        public decimal Amount { get; set; }
        public int Quantity { get; set; }
        public bool IsPercentage { get; set; }
        public decimal Rate { get; set; }
        public string PriceLevelName { get; set; }
        public string Reason { get; set; }
    }
}
