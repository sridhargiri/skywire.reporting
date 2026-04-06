using System.Collections.Generic;

namespace SkyWire.Reporting.Pipelines.Pos.Models
{
    public class PermissionGroup
    {
        public PermissionGroup()
        {
            this.Permissions = new List<Permission>();
        }

        public string Name { get; set; }
        public virtual ICollection<Permission> Permissions { get; set; }
    }
}
