namespace SkyWire.Reporting.Models
{
    using System;
    using System.ComponentModel.DataAnnotations;
    using System.ComponentModel.DataAnnotations.Schema;

    [Table("Staged.TimePunches")]
    public partial class TimePunch
    {
        [DatabaseGenerated(DatabaseGeneratedOption.Identity)]
        public Guid Id { get; set; }

        [Column(TypeName = "datetime2")]
        public DateTime CreatedDateTime { get; set; }

        [Column(TypeName = "datetime2")]
        public DateTime LocalCreatedDateTime { get; set; }

        [Column(TypeName = "date")]
        public DateTime BusinessDate { get; set; }

        [Required]
        [StringLength(128)]
        public string ApplicationId { get; set; }

        [Required]
        [StringLength(128)]
        public string ApplicationName { get; set; }

        [Required]
        [StringLength(128)]
        public string EnterpriseObjectId { get; set; }

        [Required]
        [StringLength(128)]
        public string EnterpriseName { get; set; }

        [Required]
        [StringLength(128)]
        public string SiteObjectId { get; set; }

        [Required]
        [StringLength(128)]
        public string SiteName { get; set; }

        [Required]
        [StringLength(128)]
        public string RevenueCenterObjectId { get; set; }

        [Required]
        [StringLength(128)]
        public string RevenueCenterName { get; set; }

        [Required]
        [StringLength(128)]
        public string TerminalObjectId { get; set; }

        [Required]
        [StringLength(128)]
        public string TerminalName { get; set; }

        [Required]
        [StringLength(128)]
        public string ObjectId { get; set; }

        [Required]
        [StringLength(128)]
        public string UserObjectId { get; set; }

        [Required]
        [StringLength(128)]
        public string UserName { get; set; }

        [Required]
        [StringLength(128)]
        public string FirstName { get; set; }

        [Required]
        [StringLength(128)]
        public string LastName { get; set; }

        [Required]
        [StringLength(128)]
        public string Role { get; set; }
    }
}
