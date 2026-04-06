using System.Collections.Generic;

namespace SkyWire.Reporting
{
    public class ConfigurationUserRole
    {
        public ConfigurationUserRole()
        {
            this.UserRolePermissions = new List<ConfigurationUserRolePermission>();
        }

        public ConfigurationApplication Application { get; set; }
        public string Id { get; set; }
        public string Name { get; set; }
        public IEnumerable<ConfigurationUserRolePermission> UserRolePermissions { get; set; }
        public ReportOrganization Organization { get; set; }
    }
}
