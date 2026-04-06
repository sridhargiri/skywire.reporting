using System;
using System.Collections.Generic;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace SkyWire.Reporting.Models
{
    [Table("Configuration.Terminals")]
    public class Terminal
    {
        [DatabaseGenerated(DatabaseGeneratedOption.Identity)]
        public Guid Id { get; set; }

        [Required]
        [StringLength(128)]
        public string ObjectId { get; set; }

        [Required]
        [StringLength(128)]
        public string Name { get; set; }

        [Required]
        [StringLength(128)]
        public string RevenueCenterName { get; set; }

        [Required]
        [StringLength(128)]
        public string RevenueCenterObjectId { get; set; }

        [Required]
        [StringLength(128)]
        public string SiteName { get; set; }

        [Required]
        [StringLength(128)]
        public string SiteObjectId { get; set; }

        [Required]
        [StringLength(128)]
        public string EnterpriseName { get; set; }

        [Required]
        [StringLength(128)]
        public string EnterpriseObjectId { get; set; }

        [Required]
        [StringLength(128)]
        public string ApplicationName { get; set; }

        [Required]
        [StringLength(128)]
        public string ApplicationId { get; set; }
    }
}
