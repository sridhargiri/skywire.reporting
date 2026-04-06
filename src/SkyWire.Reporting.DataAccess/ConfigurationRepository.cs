using SkyWire.Reporting.Common;
using SkyWire.Reporting.Models;
using System;
using System.Collections.Generic;
using System.Data.Entity;
using System.Linq;
using System.Threading.Tasks;

namespace SkyWire.Reporting.DataAccess
{
    public class ConfigurationRepository : IConfigurationRepository
    {
        public async Task AddTerminalsAsync(IEnumerable<Terminal> terminals)
        {
            var uniqueTerminals = terminals
                .DistinctBy(t =>
                    new
                    {
                        t.ApplicationId,
                        t.EnterpriseObjectId,
                        t.SiteObjectId,
                        t.RevenueCenterObjectId,
                        t.ObjectId,
                    })
                .ToList();

            using (var reportingContext = new ReportingContext())
            {
                foreach (var terminal in uniqueTerminals)
                {
                    var existingTerminal = await reportingContext.Terminals.FirstOrDefaultAsync(t =>
                        t.ApplicationId == terminal.ApplicationId &&
                        t.EnterpriseObjectId == terminal.EnterpriseObjectId &&
                        t.SiteObjectId == terminal.SiteObjectId &&
                        t.RevenueCenterObjectId == terminal.RevenueCenterObjectId &&
                        t.ObjectId == terminal.ObjectId);

                    if (existingTerminal == null)
                        reportingContext.Terminals.Add(terminal);
                    else
                        existingTerminal.Name = terminal.Name;
                }

                await reportingContext.SaveChangesAsync();
            }
        }

        public async Task AddRevenueCenters(IEnumerable<RevenueCenter> revenueCenters)
        {
            var uniqueRevenueCenters = revenueCenters
                .DistinctBy(rc =>
                    new
                    {
                        rc.ApplicationId,
                        rc.EnterpriseObjectId,
                        rc.ObjectId,
                        rc.SiteObjectId,
                    })
                .ToList();

            using (var reportingContext = new ReportingContext())
            {
                foreach (var revenueCenter in uniqueRevenueCenters)
                {
                    // Update revenue center
                    var existingRevenueCenter = reportingContext.RevenueCenters.FirstOrDefault(e =>
                        e.ObjectId == revenueCenter.ObjectId &&
                        e.ApplicationId == revenueCenter.ApplicationId &&
                        e.EnterpriseObjectId == revenueCenter.EnterpriseObjectId &&
                        e.SiteObjectId == revenueCenter.SiteObjectId);

                    if (existingRevenueCenter == null)
                        reportingContext.RevenueCenters.Add(revenueCenter);
                    else
                    {
                        existingRevenueCenter.Name = revenueCenter.Name;
                        existingRevenueCenter.ProfitCenterGL = revenueCenter.ProfitCenterGL;
                        existingRevenueCenter.PropertyGL = revenueCenter.PropertyGL;
                    }
                }

                await reportingContext.SaveChangesAsync();
            }
        }

        public async Task AddAllUsers(IEnumerable<User> users)
        {
            var uniqueUsers = users
                .DistinctBy(u => u.ObjectId)
                .ToList();

            using (var reportingContext = new ReportingContext())
            {
                var uniqueUserIds = uniqueUsers.Select(u => u.ObjectId);
                var existingUsers = await reportingContext.Users
                    .Where(u => uniqueUserIds.Contains(u.ObjectId))
                    .ToListAsync();

                reportingContext.Users.RemoveRange(existingUsers);
                reportingContext.Users.AddRange(uniqueUsers);

                await reportingContext.SaveChangesAsync();
            }
        }

        public async Task RemoveAllUsers(IEnumerable<User> users)
        {
            var uniqueUserIds = users
                .Select(u => u.ObjectId)
                .Distinct();

            using (var reportingContext = new ReportingContext())
            {
                var existingUsers = await reportingContext.Users
                    .Where(u => uniqueUserIds.Contains(u.ObjectId))
                    .ToListAsync();

                reportingContext.Users.RemoveRange(existingUsers);

                await reportingContext.SaveChangesAsync();
            }
        }
    }
}
