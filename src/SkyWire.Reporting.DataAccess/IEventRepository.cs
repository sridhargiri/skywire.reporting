using SkyWire.Reporting.Models;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace SkyWire.Reporting.DataAccess
{
    public interface IEventRepository
    {
        Task AddAllAsync(IEnumerable<Event> events);
    }
}
