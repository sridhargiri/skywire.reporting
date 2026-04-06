using System;
using System.Collections.Generic;

namespace SkyWire.Reporting
{
    public class ReportPaymentResponse
    {
        public Guid Id { get; set; }
        public ReportDateTime DateTime { get; set; }
        public string AccountId { get; set; }
        public Guid PaymentId { get; set; }
        public bool IsDeleted { get; set; }
    }
}
