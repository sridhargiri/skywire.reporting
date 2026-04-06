using System;

namespace SkyWire.Reporting.Pipelines.Pos.Models
{
    public class OrderUserEvent
    {
        public Guid Id { get; set; }
        public string FirstName { get; set; }
        public string LastName { get; set; }
        public string UserName { get; set; }
    }
}
