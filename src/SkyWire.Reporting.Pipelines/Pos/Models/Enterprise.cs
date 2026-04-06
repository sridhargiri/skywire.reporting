using System;
using System.Collections.Generic;

namespace SkyWire.Reporting.Pipelines.Pos.Models
{
    public class Enterprise
    {
        public Enterprise()
        {
            this.Properties = new List<Property>();
        }

        public Guid Id { get; set; }
        
        public string Name { get; set; }

        public virtual ICollection<Property> Properties { get; set; }
    }
}
