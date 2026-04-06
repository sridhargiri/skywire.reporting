namespace SkyWire.Reporting.Models
{
    using System;
    using System.ComponentModel.DataAnnotations;
    using System.ComponentModel.DataAnnotations.Schema;


    [Table("Staged.OpenCheckPayments")]
    public partial class OpenCheckPayment
    {
        [DatabaseGenerated(DatabaseGeneratedOption.Identity)]
        public Guid Id { get; set; }

        public Guid OpenCheckId { get; set; }

        public decimal Tip { get; set; }

        public decimal Amount { get; set; }

        [StringLength(128)]
        public string Reference { get; set; }

        [Column(TypeName = "datetime2")]
        public DateTime CreatedDateTime { get; set; }

        [Column(TypeName = "datetime2")]
        public DateTime LocalCreatedDateTime { get; set; }

        [Column(TypeName = "date")]
        public DateTime BusinessDate { get; set; }

        public decimal Tax { get; set; }

        [Required]
        [StringLength(128)]
        public string ObjectId { get; set; }

        [Required]
        [StringLength(128)]
        public string TipOwnerUserName { get; set; }

        [Required]
        [StringLength(128)]
        public string TipOwnerFirstName { get; set; }

        [Required]
        [StringLength(128)]
        public string TipOwnerLastName { get; set; }

        [Required]
        [StringLength(128)]
        public string AmountOwnerUserName { get; set; }

        [Required]
        [StringLength(128)]
        public string AmountOwnerFirstName { get; set; }

        [Required]
        [StringLength(128)]
        public string AmountOwnerLastName { get; set; }

        [Required]
        [StringLength(128)]
        public string PaymentStatus { get; set; }

        [Required]
        [StringLength(128)]
        public string TipOwnerUserObjectId { get; set; }

        [Required]
        [StringLength(128)]
        public string AmountOwnerUserObjectId { get; set; }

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
        [StringLength(50)]
        public string TimeZone { get; set; }

        [Required]
        [StringLength(128)]
        public string TenderArbDisplayName { get; set; }

        [Required]
        [StringLength(128)]
        public string TenderConfigurationName { get; set; }

        [Required]
        [StringLength(50)]
        public string TenderCategory { get; set; }

        [Required]
        [StringLength(50)]
        public string InterfaceName { get; set; }

        public virtual OpenCheck OpenCheck { get; set; }

        [StringLength(128)]
        public string CardNumber { get; set; }
    }
}
