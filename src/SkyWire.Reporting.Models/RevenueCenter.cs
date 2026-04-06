namespace SkyWire.Reporting.Models
{
    using System;
    using System.ComponentModel.DataAnnotations;
    using System.ComponentModel.DataAnnotations.Schema;

    [Table("Configuration.RevenueCenters")]
    public partial class RevenueCenter
    {
        [DatabaseGenerated(DatabaseGeneratedOption.Identity)]
        public Guid Id { get; set; }

        /// <summary>
        /// Guid of the Profit center
        /// </summary>
        [Required]
        [StringLength(128)]
        public string ObjectId { get; set; }

        /// <summary>
        /// Name of the profit center
        /// </summary>
        [Required]
        [StringLength(128)]
        public string Name { get; set; }

        /// <summary>
        /// Name of the property
        /// </summary>        
        [Required]
        [StringLength(128)]
        public string SiteName { get; set; }

        /// <summary>
        /// Guid of the property
        /// </summary>
        [Required]
        [StringLength(128)]
        public string SiteObjectId { get; set; }

        /// <summary>
        /// Name of the enterprise
        /// </summary>
        [Required]
        [StringLength(128)]
        public string EnterpriseName { get; set; }

        /// <summary>
        /// Guid of the enterprise
        /// </summary>
        [Required]
        [StringLength(128)]
        public string EnterpriseObjectId { get; set; }

        /// <summary>
        /// Name of the application
        /// </summary>
        [Required]
        [StringLength(128)]
        public string ApplicationName { get; set; }

        /// <summary>
        /// Guid of the application
        /// </summary>
        [Required]
        [StringLength(128)]
        public string ApplicationId { get; set; }

        /// <summary>
        /// GL Code for Profit Center
        /// </summary>
        [StringLength(128)]
        [Column("GLCode")]
        public string ProfitCenterGL { get; set; }

        /// <summary>
        /// GL Code for Property
        /// </summary>
        [StringLength(128)]
        [Column("SiteGLCode")]
        public string PropertyGL { get; set; }
    }
}
