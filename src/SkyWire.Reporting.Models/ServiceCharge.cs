namespace SkyWire.Reporting.Models
{
    using System;
    using System.Collections.Generic;
    using System.ComponentModel.DataAnnotations;
    using System.ComponentModel.DataAnnotations.Schema;

    [Table("Report.ServiceCharges")]
    public partial class ServiceCharge
    {
        [DatabaseGenerated(DatabaseGeneratedOption.Identity)]
        public Guid Id { get; set; }
        
        public Guid OrderId { get; set; }
        
        public Guid CheckId { get; set; }

        public Guid? SaleId { get; set; }

        public decimal Amount { get; set; }
        
        public decimal TaxAmount { get; set; }
        
        public decimal TaxRate { get; set; }

        public int Quantity { get; set; }

        public decimal Rate { get; set; }

        [Required]
        [StringLength(128)]
        public string Name { get; set; }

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
        public string TerminalObjectId { get; set; }

        [Required]
        [StringLength(128)]
        public string TerminalName { get; set; }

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

        public bool IsPercentage { get; set; }

        public virtual Sale Sale { get; set; }
        
        public virtual Check Check { get; set; }
        
        public virtual Order Order { get; set; }
    }
}
