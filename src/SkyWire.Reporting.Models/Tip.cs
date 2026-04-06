using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkyWire.Reporting.Models
{
    [Table("Report.Tips")]
    public class Tip
    {
        [DatabaseGenerated(DatabaseGeneratedOption.Identity)]
        public Guid Id { get; set; }

        [Required]
        [StringLength(128)]
        public string ApplicationId { get; set; }

        [Required]
        [StringLength(128)]
        public string ApplicationName { get; set; }

        [Required]
        [StringLength(128)]
        public string OwnerFirstName { get; set; }

        [Required]
        [StringLength(128)]
        public string OwnerLastName { get; set; }

        [Required]
        [StringLength(128)]
        public string OwnerUserName { get; set; }

        [Required]
        [StringLength(128)]
        public string OwnerObjectId { get; set; }

        [Required]
        [StringLength(128)]
        public string AffectedFirstName { get; set; }

        [Required]
        [StringLength(128)]
        public string AffectedLastName { get; set; }

        [Required]
        [StringLength(128)]
        public string AffectedUserName { get; set; }

        [Required]
        [StringLength(128)]
        public string AffectedObjectId { get; set; }

        [Required]
        [StringLength(128)]
        public string AuthorizedByFirstName { get; set; }

        [Required]
        [StringLength(128)]
        public string AuthorizedByLastName { get; set; }

        [Required]
        [StringLength(128)]
        public string AuthorizedByUserName { get; set; }

        [Required]
        [StringLength(128)]
        public string AuthorizedByObjectId { get; set; }

        public decimal Amount { get; set; }

        [Column(TypeName = "datetime2")]
        public DateTime CreatedDateTime { get; set; }

        [Column(TypeName = "datetime2")]
        public DateTime LocalCreatedDateTime { get; set; }

        [Column(TypeName = "date")]
        public DateTime BusinessDate { get; set; }

        [Required]
        [StringLength(128)]
        public string TipType { get; set; }

        [Required]
        [StringLength(128)]
        public string TipStatus { get; set; }

        [Required]
        [StringLength(128)]
        public string Name { get; set; }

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
    }
}
