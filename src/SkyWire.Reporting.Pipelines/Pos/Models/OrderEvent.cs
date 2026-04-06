using SkyWire.Reporting.Models;
using System;
using System.Collections.Generic;

namespace SkyWire.Reporting.Pipelines.Pos.Models
{
    public class OrderEvent
    {
        public OrderEvent()
        {
            this.DayParts = new List<DayPartEvent>();
            this.Discounts = new List<DiscountEvent>();
            this.Products = new List<ProductEvent>();
            this.Users = new List<OrderUserEvent>();
            this.PriceLevels= new List<PriceLevelEvent>();
            this.GiftCardsSold = new List<GiftCardSoldEvent>();
        }

        public DateTime BusinessStartTime { get; set; }
        public int Count { get; set; }
        public IEnumerable<DayPartEvent> DayParts { get; set; }
        public IEnumerable<DiscountEvent> Discounts { get; set; }
        public Guid ProfitCenterId { get; set; }
        public string ProfitCenterName { get; set; }
        public Guid PropertyId { get; set; }
        public string PropertyName { get; set; }
        public IEnumerable<ProductEvent> Products { get; set; }
        public Guid EnterpriseId { get; set; }
        public string EnterpriseName { get; set; }
        public Guid TerminalId { get; set; }
        public string TerminalName { get; set; }
        public ReportTerminalType TerminalType { get; set; }
        public string TimeZone { get; set; }
        public Order Order { get; set; }
        public IEnumerable<OrderUserEvent> Users { get; set; }
        public bool IsRefund { get; set; }
        public string RefundReason { get; set; }
        public long? OriginalOrderNumber { get; set; }
        public string ProfitCenterGL { get; set; }
        public string PropertyGL { get; set; }
        public IEnumerable<PriceLevelEvent> PriceLevels { get; set; }
        public IEnumerable<GiftCardSoldEvent> GiftCardsSold { get; set; }
    }
}
