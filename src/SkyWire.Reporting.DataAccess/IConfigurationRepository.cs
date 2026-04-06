using SkyWire.Reporting.Models;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace SkyWire.Reporting.DataAccess
{
    public interface IConfigurationRepository
    {
        Task AddTerminalsAsync(IEnumerable<Terminal> terminals);
        Task AddRevenueCenters(IEnumerable<RevenueCenter> revenueCenters);
        Task AddAllUsers(IEnumerable<User> users);
        Task RemoveAllUsers(IEnumerable<User> users);
    }
}
