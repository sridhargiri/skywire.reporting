using System.Collections.Generic;

namespace SkyWire.Reporting
{
    public class ReportServiceCharge : ReportData
    {
        public decimal Amount { get; set; }
        public decimal TaxAmount { get; set; }
        public decimal TaxRate { get; set; }
        public int Quantity { get; set; }
        public decimal Rate { get; set; }
        public bool IsPercentage { get; set; }
        public int CheckNumber { get; set; }
    }
}
