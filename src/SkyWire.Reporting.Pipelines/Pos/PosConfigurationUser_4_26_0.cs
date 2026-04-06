using SkyWire.Reporting.Common;
using SkyWire.Reporting.Pipelines.Pos.Models;
using SkyWire.Reporting.Transformations;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace SkyWire.Reporting.Pipelines.Pos
{
    public class PosConfigurationUser_4_26_0 : Transformation<ConfigurationUser>
    {
        public override string ApplicationName => PosConstants.APPLICATION_NAME;

        public override string Version => "4.26.0";

        public override Task<IEnumerable<ConfigurationUser>> TransformAsync(IEnumerable<AuditEvent> auditEvents) =>
            Task.FromResult(auditEvents
                .Select(e =>
                {
                    var user = e.Data.FromJson<User>();
                    var application = new ConfigurationApplication
                    {
                        Id = PosConstants.APPLICATION_ID,
                        Name = PosConstants.APPLICATION_NAME,
                    };
                    var enterprise = new ConfigurationEnterprise
                    {
                        Id = user.Enterprises.First().Id.ToString(),
                        Name = user.Enterprises.First().Name,
                    };

                    return new ConfigurationUser
                    {
                        Application = application,
                        Email = user.EmailAddress,
                        Enterprise = enterprise,
                        FirstName = user.FirstName,
                        HiredDateTime = new ReportDateTime
                        {
                            CreatedDateTime = user.HiredDate.Value.ToUniversalTime(),
                            LocalCreatedDateTime = user.HiredDate.Value,
                        },
                        Id = user.Id.ToString(),
                        IsTerminated = user.IsTerminated,
                        LastName = user.LastName,
                        PayrollId = user.ExternalPayrollId?.ToString(),
                        ScreenName = user.ScreenName,
                        UserName = user.UserName,
                        UserRoles = user.Roles
                            .Where(r => !r.IsDeleted)
                            .Select(r =>
                            {
                                var organization = new ReportOrganization
                                {
                                    Id = r.ProfitCenter?.Id.ToString() ?? r.Property?.Id.ToString() ?? enterprise.Id,
                                    Name = r.ProfitCenter?.Name ?? r.Property?.Name ?? enterprise.Name,
                                    OrganizationTier = r.ProfitCenter != null ? ReportOrganizationTier.RevenueCenter :
                                                       r.Property != null ? ReportOrganizationTier.Site :
                                                       ReportOrganizationTier.Enterprise,
                                };

                                return new ConfigurationUserRole
                                {
                                    Application = application,
                                    Id = r.Id.ToString(),
                                    Name = r.Name,
                                    Organization = organization,
                                    UserRolePermissions = r.PermissionGroup?.Permissions
                                        .Where(p => !p.IsDeleted)
                                        .Select(p =>
                                            new ConfigurationUserRolePermission
                                            {
                                                Application = application,
                                                Id = p.Id.ToString(),
                                                Name = p.Name,
                                                Organization = organization,
                                            })
                                        .ToList(),
                                };
                            })
                            .ToList(),
                    };
                }));
    }
}
