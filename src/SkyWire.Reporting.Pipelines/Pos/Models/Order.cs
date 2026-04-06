using SkyWire.Reporting.Models;
using System;
using System.Collections.Generic;

namespace SkyWire.Reporting.Pipelines.Pos.Models
{
    public class Order
    {
        public Order()
        {
            this.Transactions = new List<Transaction>();
            this.Sales = new List<Sale>();
            this.CustomerOrders = new List<CustomerOrder>();
            this.ServiceChargeClones = new List<SurchargeConfigurationClone>();
        }

        public string HumanReadableOrderId { get; set; }
        public DateTime OpenDateStamp { get; set; }
        public string TableName { get; set; }
        public int GuestCount { get; set; }
        public DateTime ClosedDateStamp { get; set; }
        public Guid UserId { get; set; }
        public Guid CustomerId { get; set; }
        public Guid TerminalWhereCreatedId { get; set; }
        public Guid ProfitCenterId { get; set; }
        public DateTime LastModifiedDateStamp { get; set; } = DateTime.Now;
        public virtual ICollection<Transaction> Transactions { get; set; }
        public virtual ICollection<Sale> Sales { get; set; }
        public virtual ICollection<CustomerOrder> CustomerOrders { get; set; }
        public virtual ICollection<SurchargeConfigurationClone> ServiceChargeClones { get; set; }
        public Guid Id { get; set; }
        public string Name { get; set; }
        public string ExtendedData { get; set; }
        public bool IsRefund { get; set; }
        public DateTime CreatedDate { get; set; }
        public Guid? ActiveOnTerminalId { get; set; }
        public virtual OrderAssociation OrderAssociation { get; set; }
        public string Memo { get; set; }
        public bool IsClosed { get; set; }
        public CloseType? CloseType { get; set; }

        public DateTime UtcOpenDateStamp { get; set; }

        public DateTime UtcCreatedDate { get; set; }

        public DateTime? UtcClosedDateStamp { get; set; }
        public int OrderType { get; set; }
    }
}