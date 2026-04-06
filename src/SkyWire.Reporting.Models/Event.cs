using System;
using System.ComponentModel.DataAnnotations;
using System.ComponentModel.DataAnnotations.Schema;

namespace SkyWire.Reporting.Models
{
    [Table("Report.Events")]
    public class Event
    {
        [DatabaseGenerated(DatabaseGeneratedOption.Identity)]
        public Guid Id { get; set; }

        [Required]
        [StringLength(50)]
        public string Action { get; set; }

        [StringLength(128)]
        public string ApplicationName { get; set; }

        [Required]
        [MaxLength]
        public string Data { get; set; }

        [MaxLength]
        public string Metadata { get; set; }

        [Column(TypeName = "datetime2")]
        public DateTime CreatedDateTime { get; set; }

        [Column(TypeName = "datetime2")]
        public DateTime LocalCreatedDateTime { get; set; }

        [Column(TypeName = "datetime2")]
        public DateTime BusinessDate { get; set; }

        [StringLength(128)]
        public string UserName { get; set; }

        [StringLength(128)]
        public string FirstName { get; set; }

        [StringLength(128)]
        public string LastName { get; set; }

        [StringLength(128)]
        public string AuthorizedByUserName { get; set; }

        [StringLength(128)]
        public string AuthorizedByFirstName { get; set; }

        [StringLength(128)]
        public string AuthorizedByLastName { get; set; }

        [StringLength(50)]
        public string Version { get; set; }

        [StringLength(128)]
        public string AuthorizedByObjectId { get; set; }

        [StringLength(128)]
        public string UserObjectId { get; set; }

        [StringLength(512)]
        public string Key { get; set; }
    }
}
