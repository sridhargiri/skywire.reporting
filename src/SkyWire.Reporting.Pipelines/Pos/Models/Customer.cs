using System;
using System.Collections.Generic;

namespace SkyWire.Reporting.Pipelines.Pos.Models
{
    public class Customer
    {
        public Customer()
        {
            this.CustomerOrders = new List<CustomerOrder>();
        }

        public Guid Id { get; set; }

        public Guid PluginId { get; set; }  

        public virtual Plugin Plugin { get; set; }        

        public string Name { get; set; }

        public string AccountNumber { get; set; }

        public virtual ICollection<CustomerOrder> CustomerOrders { get; set; }
    }
}
