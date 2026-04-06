using System;
using System.Collections.Generic;

namespace SkyWire.Reporting
{
    public class ReportOrder
    {
        public ReportOrder()
        {
            this.Checks = new List<ReportCheck>();
            this.OrderCustomers = new List<ReportOrderCustomer>();
            this.GiftCardsSold = new List<ReportGiftCardSold>();
        }

        public string Id { get; set; }
        public long Number { get; set; }
        public ConfigurationApplication Application { get; set; }
        public ConfigurationRevenueCenter RevenueCenter { get; set; }
        public ConfigurationTerminal Terminal { get; set; }
        public string ParentOrderId { get; set; }
        public string ChildOrderId { get; set; }
        public ReportDateTime DateTime { get; set; }
        public IEnumerable<ReportCheck> Checks { get; set; }
        public long? OriginalOrderNumber { get; set; }
        public int GuestsCount { get; set; }
        public ReportCloseType? CloseType { get; set; }
        public IEnumerable<ReportOrderCustomer> OrderCustomers { get; set; }
        public IEnumerable<ReportGiftCardSold> GiftCardsSold { get; set; }
    }
}
