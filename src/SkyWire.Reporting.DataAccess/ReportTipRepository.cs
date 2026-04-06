using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using SkyWire.Reporting.Common;
using SkyWire.Reporting.Models;

namespace SkyWire.Reporting.DataAccess
{
    public class ReportTipRepository : IReportTipRepository
    {
        public async Task AddAllAsync(IEnumerable<Tip> tips)
        {
            var uniqueTips = tips
                .OrderByDescending(t => t.CreatedDateTime)
                .DistinctBy(t => t.ObjectId)
                .ToList();

            using (var reportingContext = new ReportingContext())
            {
                foreach (var tip in uniqueTips)
                {
                    var existingTip = reportingContext.Tips.SingleOrDefault(t => t.ObjectId == tip.ObjectId);

                    if (existingTip != null)
                        reportingContext.Tips.Remove(existingTip);

                    reportingContext.Tips.Add(tip);
                }

                await reportingContext.SaveChangesAsync();
            }
        }

        public async Task DeleteAllAsync(IEnumerable<Tip> tips)
        {
            var uniqueTips = tips
                .OrderByDescending(t => t.CreatedDateTime)
                .DistinctBy(t => t.ObjectId)
                .ToList();

            using (var reportingContext = new ReportingContext())
            {
                foreach (var tip in uniqueTips)
                {
                    var existingTip = reportingContext.Tips.SingleOrDefault(t => t.ObjectId == tip.ObjectId);

                    if (existingTip != null)
                        reportingContext.Tips.Remove(existingTip);
                }

                await reportingContext.SaveChangesAsync();
            }
        }
    }
}
