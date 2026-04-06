using System;
using System.Collections.Generic;

namespace SkyWire.Reporting
{
    public class ReportGiftCardSold
    {
        public Guid Id { get; set; }
        public ReportDateTime DateTime { get; set; }
        public string GiftCardNumber { get; set; }
        public string Name { get; set; }
        public Guid OrderId { get; set; }
        public decimal Amount { get; set; }
        public bool IsDeleted { get; set; }
    }
}
