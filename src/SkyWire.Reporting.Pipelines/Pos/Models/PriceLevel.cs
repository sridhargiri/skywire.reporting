using System;

namespace SkyWire.Reporting.Pipelines.Pos.Models
{
    public class PriceLevel
    {
        public Guid Id { get; set; }

        public string Name { get; set; }

        public DateTime DateCreated { get; set; }
    }
}
