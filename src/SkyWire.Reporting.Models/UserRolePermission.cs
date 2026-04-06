namespace SkyWire.Reporting.Models
{
    using System;
    using System.ComponentModel.DataAnnotations;
    using System.ComponentModel.DataAnnotations.Schema;

    [Table("Configuration.UserRolePermissions")]
    public partial class UserRolePermission
    {
        [DatabaseGenerated(DatabaseGeneratedOption.Identity)]
        public Guid Id { get; set; }

        public Guid UserRoleId { get; set; }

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

        public virtual UserRole UserRole { get; set; }
    }
}
