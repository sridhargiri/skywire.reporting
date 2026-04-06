using SkyWire.Reporting.Models;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace SkyWire.Reporting.DataAccess
{
    public class EventRepository : IEventRepository
    {
        public async Task AddAllAsync(IEnumerable<Event> events)
        {
            using (var reportingContext = new ReportingContext())
            {
                reportingContext.Events.AddRange(events);
                await reportingContext.SaveChangesAsync();
            }
        }
    }
}

