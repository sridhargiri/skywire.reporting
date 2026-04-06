using System;

namespace SkyWire.Reporting.Pipelines.Pos.Models
{
    public class Permission
    {
        public Guid Id { get; set; }
        public bool IsDeleted { get; set; }
        public string Name { get; set; }
    }
}
