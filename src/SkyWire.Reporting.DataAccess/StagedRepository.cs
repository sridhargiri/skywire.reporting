using SkyWire.Reporting.Common;
using SkyWire.Reporting.Models;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace SkyWire.Reporting.DataAccess
{
    public class StagedRepository  : IStagedRepository
    {
        public async Task AddAllOpenChecksAsync(IEnumerable<OpenCheck> openChecks)
        {
            var uniqueChecks = openChecks
                .OrderByDescending(c => c.CreatedDateTime)
                .DistinctBy(c => 
                    new
                    {
                        c.OrderObjectId,
                        c.Number,
                    })
                .ToList();
            
            using (var context = new ReportingContext())
            {
                var openCheckIds = uniqueChecks.Select(c => c.OrderObjectId);
                var existingOpenChecks = context.OpenChecks.Where(c => openCheckIds.Contains(c.OrderObjectId));

                if (existingOpenChecks.Any())
                    context.OpenChecks.RemoveRange(existingOpenChecks);

                context.OpenChecks.AddRange(uniqueChecks);
                await context.SaveChangesAsync();
            }
        }

        public async Task RemoveAllOpenChecksAsync(IEnumerable<string> orderIds)
        {
            using (var context = new ReportingContext())
            {
                var existingOpenChecks = context.OpenChecks.Where(c => orderIds.Contains(c.OrderObjectId));
                if (!existingOpenChecks.Any())
                    return;

                context.OpenChecks.RemoveRange(existingOpenChecks);
                await context.SaveChangesAsync();
            }
        }

        public async Task AddAllTimePunchesAsync(IEnumerable<TimePunch> timePunches)
        {
            var uniqueTimePunches = timePunches
                .OrderByDescending(c => c.CreatedDateTime)
                .DistinctBy(c => c.ObjectId)
                .ToList();
            
            using (var context = new ReportingContext())
            {
                var timePunchIds = uniqueTimePunches.Select(t => t.ObjectId);
                var existingTimePunches = context.TimePunches.Where(t => timePunchIds.Contains(t.ObjectId));

                if (existingTimePunches.Any())
                    context.TimePunches.RemoveRange(existingTimePunches);

                context.TimePunches.AddRange(uniqueTimePunches);
                await context.SaveChangesAsync();
            }
        }

        public async Task RemoveAllTimePunchesAsync(IEnumerable<string> timePunchIds)
        {
            using (var context = new ReportingContext())
            {
                var existingTimePunches = context.TimePunches.Where(t => timePunchIds.Contains(t.ObjectId));

                if (!existingTimePunches.Any())
                    return;

                context.TimePunches.RemoveRange(existingTimePunches);
                await context.SaveChangesAsync();
            }
        }
    }
}
