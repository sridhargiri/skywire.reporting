using System.Collections.Generic;

namespace SkyWire.Reporting
{
    public class ConfigurationUser
    {
        public ConfigurationUser()
        {
            this.UserRoles = new List<ConfigurationUserRole>();
        }

        public ConfigurationApplication Application { get; set; }
        public string Email { get; set; }
        public ConfigurationEnterprise Enterprise { get; set; }
        public string FirstName { get; set; }
        public ReportDateTime HiredDateTime { get; set; }
        public string Id { get; set; }
        public bool IsTerminated { get; set; }
        public string LastName { get; set; }
        public string PayrollId { get; set; }
        public string ScreenName { get; set; }
        public string UserName { get; set; }
        public IEnumerable<ConfigurationUserRole> UserRoles { get; set; }
    }
}
