
namespace SkyWire.Reporting.Models
{
    using System;
    using System.Collections.Generic;
    using System.ComponentModel.DataAnnotations;
    using System.ComponentModel.DataAnnotations.Schema;

    [Table("Report.PaymentResponses")]
    public partial class PaymentResponse
    {        
        [Key]
        public Guid Id { get; set; }               
        public virtual Payment Payment { get; set; }
        public Guid PaymentId { get; set; }

        [Column(TypeName = "datetime2")]
        public DateTime BusinessDate { get; set; }

        [Column(TypeName = "datetime2")]
        public DateTime CreatedDateTime { get; set; }

        [Column(TypeName = "datetime2")]
        public DateTime LocalCreatedDateTime { get; set; }


        [StringLength(128)]
        public string AccountId { get; set; }
        public bool IsDeleted { get; set; }
    }
}
