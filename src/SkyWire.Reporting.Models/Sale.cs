namespace SkyWire.Reporting.Models
{
    using System;
    using System.Collections.Generic;
    using System.ComponentModel.DataAnnotations;
    using System.ComponentModel.DataAnnotations.Schema;

    [Table("Report.Sales")]
    public partial class Sale
    {
        [System.Diagnostics.CodeAnalysis.SuppressMessage("Microsoft.Usage", "CA2214:DoNotCallOverridableMethodsInConstructors")]
        public Sale()
        {
            Discounts = new HashSet<Discount>();
            Gratuities = new HashSet<Gratuity>();
            ServiceCharges = new HashSet<ServiceCharge>();
            Taxes = new HashSet<Tax>();
        }

        [DatabaseGenerated(DatabaseGeneratedOption.Identity)]
        public Guid Id { get; set; }

        public Guid CheckId { get; set; }

        public decimal Amount { get; set; }

        public decimal Quantity { get; set; }

        public decimal Cost { get; set; }

        public decimal OriginalAmount { get; set; }

        [Required]
        [StringLength(128)]
        public string ProductName { get; set; }

        [Required]
        [StringLength(128)]
        public string RevenueTypeName { get; set; }

        [Required]
        [StringLength(50)]
        public string SaleType { get; set; }

        [Required]
        [StringLength(50)]
        public string SaleStatus { get; set; }

        public bool IsNonSalesRevenue { get; set; }

        public decimal NetSales { get; set; }

        public Guid? ParentSaleIdWhenModifier { get; set; }
        
        public Guid? ImmediateParentSaleId { get; set; } 

        [StringLength(128)]
        public string PriceLevelName { get; set; }

        [StringLength(256)]
        public string Tags { get; set; }

        [Required]
        [StringLength(128)]
        public string TerminalObjectId { get; set; }

        [Required]
        [StringLength(128)]
        public string TerminalName { get; set; }

        [Required]
        [StringLength(128)]
        public string UserName { get; set; }

        [Required]
        [StringLength(128)]
        public string FirstName { get; set; }

        [Required]
        [StringLength(128)]
        public string LastName { get; set; }

        [Column(TypeName = "datetime2")]
        public DateTime CreatedDateTime { get; set; }

        [Column(TypeName = "datetime2")]
        public DateTime BusinessDate { get; set; }

        [Required]
        [StringLength(128)]
        public string UserObjectId { get; set; }

        [Required]
        [StringLength(128)]
        public string ObjectId { get; set; }

        [Column(TypeName = "datetime2")]
        public DateTime LocalCreatedDateTime { get; set; }

        public decimal GrossSales { get; set; }

        [StringLength(128)]
        public string ProductGroupName { get; set; }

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

        public Guid? SplitGroupId { get; set; }

        public virtual Check Check { get; set; }

        public DateTime? CustomerDateOfBirth { get; set; }

        [System.Diagnostics.CodeAnalysis.SuppressMessage("Microsoft.Usage", "CA2227:CollectionPropertiesShouldBeReadOnly")]
        public virtual ICollection<Discount> Discounts { get; set; }

        [System.Diagnostics.CodeAnalysis.SuppressMessage("Microsoft.Usage", "CA2227:CollectionPropertiesShouldBeReadOnly")]
        public virtual ICollection<Gratuity> Gratuities { get; set; }

        [System.Diagnostics.CodeAnalysis.SuppressMessage("Microsoft.Usage", "CA2227:CollectionPropertiesShouldBeReadOnly")]
        public virtual ICollection<ServiceCharge> ServiceCharges { get; set; }

        [System.Diagnostics.CodeAnalysis.SuppressMessage("Microsoft.Usage", "CA2227:CollectionPropertiesShouldBeReadOnly")]
        public virtual ICollection<Tax> Taxes { get; set; }
    }
}
