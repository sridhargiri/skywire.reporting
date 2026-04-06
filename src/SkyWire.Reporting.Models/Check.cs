namespace SkyWire.Reporting.Models
{
    using System;
    using System.Collections.Generic;
    using System.ComponentModel.DataAnnotations;
    using System.ComponentModel.DataAnnotations.Schema;

    [Table("Report.Checks")]
    public partial class Check
    {
        [System.Diagnostics.CodeAnalysis.SuppressMessage("Microsoft.Usage", "CA2214:DoNotCallOverridableMethodsInConstructors")]
        public Check()
        {
            this.Accounts = new HashSet<Account>();
            this.Payments = new HashSet<Payment>();
            this.Sales = new HashSet<Sale>();
            this.ServiceCharges = new HashSet<ServiceCharge>();
        }

        [DatabaseGenerated(DatabaseGeneratedOption.Identity)]
        public Guid Id { get; set; }

        public long Number { get; set; }

        [Obsolete]
        public int GuestsCount { get; set; }

        public Guid OrderId { get; set; }

        [Column(TypeName = "datetime2")]
        public DateTime OpenDateTime { get; set; }

        [Column(TypeName = "datetime2")]
        public DateTime ClosedDateTime { get; set; }

        public decimal PaymentsTotal { get; set; }

        public decimal NetSalesTotal { get; set; }

        public decimal GrossSalesTotal { get; set; }

        public decimal DiscountsTotal { get; set; }

        public int DiscountsCount { get; set; }

        public decimal CompsTotal { get; set; }

        public int CompsCount { get; set; }

        public decimal VoidsTotal { get; set; }

        public int VoidsCount { get; set; }

        public decimal AutoGratuitiesTotal { get; set; }

        public int AutoGratuitiesCount { get; set; }

        public decimal ManualGratuitiesTotal { get; set; }

        public int ManualGratuitiesCount { get; set; }

        public decimal ServiceChargesTotal { get; set; }

        public int ServiceChargesCount { get; set; }

        public decimal ServiceChargeTaxesTotal { get; set; }

        public int ServiceChargeTaxesCount { get; set; }

        public decimal ExclusiveTaxesTotal { get; set; }

        public decimal InclusiveTaxesTotal { get; set; }

        public decimal AllTaxTotals { get; set; }

        public decimal TipsTotal { get; set; }

        public decimal AllGratuityTotals { get; set; }

        public decimal IsNonSalesRevenueTotal { get; set; }

        public int SalesCount { get; set; }

        [Required]
        [StringLength(128)]
        public string UserName { get; set; }

        [Required]
        [StringLength(128)]
        public string FirstName { get; set; }

        [Required]
        [StringLength(128)]
        public string LastName { get; set; }

        public bool IsRefund { get; set; }

        [StringLength(128)]
        public string Memo { get; set; }

        [Column(TypeName = "datetime2")]
        public DateTime BusinessDate { get; set; }

        [Required]
        [StringLength(128)]
        public string UserObjectId { get; set; }

        public int AllTaxesCount { get; set; }

        public int ExclusiveTaxesCount { get; set; }

        public int InclusiveTaxesCount { get; set; }

        [Required]
        [StringLength(128)]
        public string ObjectId { get; set; }

        [Column(TypeName = "datetime2")]
        public DateTime LocalClosedDateTime { get; set; }

        [Column(TypeName = "datetime2")]
        public DateTime LocalOpenDateTime { get; set; }

        [StringLength(128)]
        public string Daypart { get; set; }

        [StringLength(128)]
        public string Name { get; set; }

        [StringLength(128)]
        public string AuthorizedByUserName { get; set; }

        [StringLength(128)]
        public string AuthorizedByFirstName { get; set; }

        [StringLength(128)]
        public string AuthorizedByLastName { get; set; }

        [StringLength(128)]
        public string ApplicationId { get; set; }

        [StringLength(128)]
        public string ApplicationName { get; set; }

        [StringLength(128)]
        public string EnterpriseObjectId { get; set; }

        [StringLength(128)]
        public string EnterpriseName { get; set; }

        [StringLength(128)]
        public string SiteObjectId { get; set; }

        [StringLength(128)]
        public string SiteName { get; set; }

        [StringLength(128)]
        public string RevenueCenterObjectId { get; set; }

        [StringLength(128)]
        public string RevenueCenterName { get; set; }

        [StringLength(128)]
        public string TerminalObjectId { get; set; }

        [StringLength(128)]
        public string TerminalName { get; set; }

        public int Count { get; set; }

        [StringLength(50)]
        public string RefundReason { get; set; }

        public virtual Order Order { get; set; }

        [System.Diagnostics.CodeAnalysis.SuppressMessage("Microsoft.Usage", "CA2227:CollectionPropertiesShouldBeReadOnly")]
        public virtual ICollection<Account> Accounts { get; set; }

        [System.Diagnostics.CodeAnalysis.SuppressMessage("Microsoft.Usage", "CA2227:CollectionPropertiesShouldBeReadOnly")]
        public virtual ICollection<Payment> Payments { get; set; }

        [System.Diagnostics.CodeAnalysis.SuppressMessage("Microsoft.Usage", "CA2227:CollectionPropertiesShouldBeReadOnly")]
        public virtual ICollection<Sale> Sales { get; set; }
        
        public int OrderType { get; set; }
        
        public virtual ICollection<ServiceCharge> ServiceCharges { get; set; }

        public int TerminalType { get; set; }
    }
}
