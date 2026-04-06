using System;

namespace SkyWire.Reporting.Pipelines.Pos.Models
{
    public class Role
    {
        public Guid Id { get; set; }
        public bool IsDeleted { get; set; }
        public ProfitCenter ProfitCenter { get; set; }
        public Guid? ProfitCenterId { get; set; }
        public Property Property { get; set; }
        public Guid? PropertyId { get; set; }
        public Guid UserId { get; set; }
        public virtual User  User { get; set; }
        public string Name { get; set; }

        public virtual PermissionGroup PermissionGroup { get; set; }
    }
}
