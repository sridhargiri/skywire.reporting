using SkyWire.Reporting.Models;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace SkyWire.Reporting.DataAccess
{
    public interface IStagedRepository
    {
        Task AddAllTimePunchesAsync(IEnumerable<TimePunch> timePunches);
        Task RemoveAllTimePunchesAsync(IEnumerable<string> timePunchIds);
    }
}
