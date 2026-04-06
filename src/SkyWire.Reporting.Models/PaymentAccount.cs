namespace SkyWire.Reporting.Models
{
    using System;
    using System.Collections.Generic;
    using System.ComponentModel.DataAnnotations;
    using System.ComponentModel.DataAnnotations.Schema;

    [Table("Report.PaymentAccounts")]
    public partial class PaymentAccount
    {
        [Key]
        public Guid PaymentId { get; set; }

        [Required]
        [StringLength(128)]
        public string AccountType { get; set; }

        [StringLength(128)]
        public string FirstName { get; set; }

        [StringLength(128)]
        public string LastName { get; set; }

        [StringLength(128)]
        public string DisplayName { get; set; }

        [Required]
        [StringLength(50)]
        public string Number { get; set; }

        [Column(TypeName = "datetime2")]
        public DateTime CreatedDateTime { get; set; }

        [Column(TypeName = "datetime2")]
        public DateTime BusinessDate { get; set; }

        [Required]
        [StringLength(128)]
        public string ObjectId { get; set; }

        [Column(TypeName = "datetime2")]
        public DateTime LocalCreatedDateTime { get; set; }

        public decimal Balance { get; set; }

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

        public virtual Payment Payment { get; set; }
    }
}
