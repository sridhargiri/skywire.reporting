namespace SkyWire.Reporting.Models
{
    using System;
    using System.Collections.Generic;
    using System.ComponentModel.DataAnnotations;
    using System.ComponentModel.DataAnnotations.Schema;

    [Table("Report.Orders")]
    public partial class Order
    {
        [System.Diagnostics.CodeAnalysis.SuppressMessage("Microsoft.Usage", "CA2214:DoNotCallOverridableMethodsInConstructors")]
        public Order()
        {
            this.Checks = new HashSet<Check>();
            this.OrderCustomers = new HashSet<OrderCustomer>();
            this.GiftCardsSold = new HashSet<GiftCardSold>();
            this.ServiceCharges = new HashSet<ServiceCharge>();
        }

        [DatabaseGenerated(DatabaseGeneratedOption.Identity)]
        public Guid Id { get; set; }

        public long Number { get; set; }

        [Required]
        [StringLength(128)]
        public string TerminalObjectId { get; set; }

        [Required]
        [StringLength(128)]
        public string TerminalName { get; set; }

        [Required]
        [StringLength(128)]
        public string EnterpriseObjectId { get; set; }

        [Required]
        [StringLength(128)]
        public string EnterpriseName { get; set; }

        [Required]
        [StringLength(128)]
        public string RevenueCenterObjectId { get; set; }

        [Required]
        [StringLength(128)]
        public string RevenueCenterName { get; set; }

        [Required]
        [StringLength(128)]
        public string SiteObjectId { get; set; }

        [Required]
        [StringLength(128)]
        public string SiteName { get; set; }

        [Column(TypeName = "datetime2")]
        public DateTime CreatedDateTime { get; set; }

        [Required]
        [StringLength(50)]
        public string TimeZone { get; set; }

        [Column(TypeName = "datetime2")]
        public DateTime BusinessDate { get; set; }

        [StringLength(128)]
        public string ParentOrderObjectId { get; set; }

        [StringLength(128)]
        public string ChildOrderObjectId { get; set; }

        [Required]
        [StringLength(128)]
        public string ObjectId { get; set; }

        [StringLength(128)]
        public string ApplicationId { get; set; }

        [StringLength(128)]
        public string ApplicationName { get; set; }

        [Required]
        public int GuestsCount { get; set; }

        public int? CloseType { get; set; }

        [System.Diagnostics.CodeAnalysis.SuppressMessage("Microsoft.Usage", "CA2227:CollectionPropertiesShouldBeReadOnly")]
        public virtual ICollection<Check> Checks { get; set; }
        public virtual ICollection<OrderCustomer> OrderCustomers { get; set; }
        public virtual ICollection<GiftCardSold> GiftCardsSold { get; set; }
        public virtual ICollection<ServiceCharge> ServiceCharges { get; set; }

        [Column(TypeName = "datetime2")]
        public DateTime LocalCreatedDateTime { get; set; }
    }
}
