using System;
using System.Collections.Generic;

namespace SkyWire.Reporting.Pipelines.Pos.Models
{
    public class User
    {
        public User()
        {
            this.Enterprises = new List<Enterprise>();
            this.Roles = new List<Role>();
        }

        public Guid Id { get; set; }
        public virtual ICollection<Enterprise> Enterprises { get; set; }
        public string UserName { get; set; }
        public string FirstName { get; set; }
        public string LastName { get; set; }
        public string ScreenName { get; set; }
        public DateTime? HiredDate { get; set; }
        public string EmailAddress { get; set; }
        public virtual ICollection<Role> Roles { get; set; }
        public bool IsTerminated { get; set; }
        public long? ExternalPayrollId { get; set; }
    }
}
