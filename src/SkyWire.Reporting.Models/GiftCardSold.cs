
namespace SkyWire.Reporting.Models
{
    using System;
    using System.Collections.Generic;
    using System.ComponentModel.DataAnnotations;
    using System.ComponentModel.DataAnnotations.Schema;

    [Table("Report.GiftCards")]
    public partial class GiftCardSold
    {        
        [Key]
        public Guid Id { get; set; }               
        public virtual Order Order { get; set; }
        public Guid OrderId { get; set; }

        [Column(TypeName = "datetime2")]
        public DateTime BusinessDate { get; set; }

        [Column(TypeName = "datetime2")]
        public DateTime CreatedDateTime { get; set; }

        [Column(TypeName = "datetime2")]
        public DateTime LocalCreatedDateTime { get; set; }

        [StringLength(128)]
        public string GiftCardNumber { get; set; }

        [StringLength(128)]
        public string Name { get; set; }
        public decimal Amount { get; set; }
        public bool IsDeleted { get; set; }
    }
}
