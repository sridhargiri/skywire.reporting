using System;

namespace SkyWire.Reporting.Pipelines.Pos.Models
{
    public class GiftCardSoldEvent
    { 
        public Guid Id { get; set; }
        public string GiftCardNumber { get; set; }
        public string Name { get; set; }
        public decimal Amount { get; set; }
        public bool IsDeleted { get; set; }
    }
}
