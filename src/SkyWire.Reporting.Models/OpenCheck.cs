namespace SkyWire.Reporting.Models
{
    using System;
    using System.Collections.Generic;
    using System.ComponentModel.DataAnnotations;
    using System.ComponentModel.DataAnnotations.Schema;

    [Table("Staged.OpenChecks")]
    public partial class OpenCheck
    {
        [System.Diagnostics.CodeAnalysis.SuppressMessage("Microsoft.Usage", "CA2214:DoNotCallOverridableMethodsInConstructors")]
        public OpenCheck()
        {
            OpenCheckPayments = new HashSet<OpenCheckPayment>();
        }

        [DatabaseGenerated(DatabaseGeneratedOption.Identity)]
        public Guid Id { get; set; }

        [StringLength(128)]
        public string Name { get; set; }

        public long Number { get; set; }

        public long OrderNumber { get; set; }

        public int GuestCount { get; set; }

        [Column(TypeName = "datetime2")]
        public DateTime CreatedDateTime { get; set; }

        [Column(TypeName = "datetime2")]
        public DateTime LocalCreatedDateTime { get; set; }

        [Column(TypeName = "date")]
        public DateTime BusinessDate { get; set; }

        public decimal GrossSalesTotal { get; set; }

        public decimal InclusiveTaxesTotal { get; set; }

        public decimal ExclusiveTaxesTotal { get; set; }

        public decimal NetSalesTotal { get; set; }

        public decimal AutoGratuitiesTotal { get; set; }

        public decimal ManualGratuitiesTotal { get; set; }

        public decimal ServiceChargesTotal { get; set; }

        public decimal DiscountsTotal { get; set; }

        public decimal PaymentTotals { get; set; }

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

        public decimal VoidsTotal { get; set; }

        public decimal CompsTotal { get; set; }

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

        public decimal IsNonSalesRevenueTotal { get; set; }

        [Required]
        [StringLength(128)]
        public string OrderObjectId { get; set; }

        [Required]
        [StringLength(50)]
        public string TimeZone { get; set; }

        public long? OriginalOrderNumber { get; set; }

        public int Count { get; set; }

        [System.Diagnostics.CodeAnalysis.SuppressMessage("Microsoft.Usage", "CA2227:CollectionPropertiesShouldBeReadOnly")]
        public virtual ICollection<OpenCheckPayment> OpenCheckPayments { get; set; }
    }
}
