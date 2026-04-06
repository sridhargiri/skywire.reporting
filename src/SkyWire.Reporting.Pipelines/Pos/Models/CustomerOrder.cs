using System;

namespace SkyWire.Reporting.Pipelines.Pos.Models
{
    public class CustomerOrder
    {
        public Guid Id { get; set; }
        public bool IsDeleted { get; set; }
        public Customer Customer { get; set; }
        public Guid CustomerId { get; set; }
        public string Name { get; set; }
        public int OwningCheckNumber { get; set; }
        public decimal AccountBalance { get; set; }
        public DateTime CreatedDate { get; set; }
    }
}
