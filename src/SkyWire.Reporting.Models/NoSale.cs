using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkyWire.Reporting.Models
{
    [Table("Report.NoSales")]
    public partial class NoSale
    { 
        [DatabaseGenerated(DatabaseGeneratedOption.Identity)]
        public Guid Id { get; set; }

        [Required]
        [StringLength(120)]
        public string Name { get; set; }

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
        public string AuthorizedByObjectId { get; set; }

        [Required]
        [StringLength(128)]
        public string AuthorizedByUserName { get; set; }

        [Required]
        [StringLength(128)]
        public string AuthorizedByFirstName { get; set; }

        [Required]
        [StringLength(128)]
        public string AuthorizedByLastName { get; set; }

        [Required]
        [StringLength(50)]
        public string TimeZone { get; set; }

        [Required]
        [StringLength(120)]
        public string DrawerName { get; set; }

        [Required]
        [StringLength(50)]
        public string ActionType { get; set; }

        [Required]
        public decimal Amount { get; set; }
    }
}
