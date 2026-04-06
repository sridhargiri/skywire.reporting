namespace SkyWire.Reporting.Models
{
    using System;
    using System.Collections.Generic;
    using System.ComponentModel.DataAnnotations;
    using System.ComponentModel.DataAnnotations.Schema;

    [Table("Configuration.UserRoles")]
    public partial class UserRole
    {
        [System.Diagnostics.CodeAnalysis.SuppressMessage("Microsoft.Usage", "CA2214:DoNotCallOverridableMethodsInConstructors")]
        public UserRole()
        {
            UserRolePermissions = new HashSet<UserRolePermission>();
        }

        [DatabaseGenerated(DatabaseGeneratedOption.Identity)]
        public Guid Id { get; set; }

        public Guid UserId { get; set; }

        [Required]
        [StringLength(128)]
        public string ObjectId { get; set; }

        [Required]
        [StringLength(128)]
        public string ApplicationName { get; set; }

        [Required]
        [StringLength(128)]
        public string ApplicationId { get; set; }

        [Required]
        [StringLength(128)]
        public string OrganizationName { get; set; }

        [Required]
        [StringLength(128)]
        public string OrganizationObjectId { get; set; }

        [Required]
        [StringLength(128)]
        public string OrganizationTier { get; set; }

        [Required]
        [StringLength(128)]
        public string Name { get; set; }

        [System.Diagnostics.CodeAnalysis.SuppressMessage("Microsoft.Usage", "CA2227:CollectionPropertiesShouldBeReadOnly")]
        public virtual ICollection<UserRolePermission> UserRolePermissions { get; set; }

        public virtual User User { get; set; }
    }
}
