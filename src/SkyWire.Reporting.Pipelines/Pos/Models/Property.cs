using System;
using System.Collections.Generic;

namespace SkyWire.Reporting.Pipelines.Pos.Models
{
    public class Property
    {
        public Property()
        {
            this.ProfitCenters = new List<ProfitCenter>();
        }

        public Guid EnterpriseId { get; set; }

        public Guid Id { get; set; }

        public string Name { get; set; }

        public string TimeZone { get; set; }

        public ICollection<ProfitCenter> ProfitCenters { get; set; }
    }
}
