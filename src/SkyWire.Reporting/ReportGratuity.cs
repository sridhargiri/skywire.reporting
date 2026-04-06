namespace SkyWire.Reporting
{
    public class ReportGratuity : ReportData
    {
        public decimal Amount { get; set; }
        public int Quantity { get; set; }
        public decimal Rate { get; set; }
        public ReportGratuityType GratuityType { get; set; }

    }
}
