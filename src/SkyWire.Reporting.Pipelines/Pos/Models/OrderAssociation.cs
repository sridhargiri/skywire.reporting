using System;

namespace SkyWire.Reporting.Pipelines.Pos.Models
{
    public class OrderAssociation
    {
        public Guid OrderId { get; set; }
        public Guid? ParentOrderId { get; set; }
        public Guid? ChildOrderId { get; set; }
    }
}
