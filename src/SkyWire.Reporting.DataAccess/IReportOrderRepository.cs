using SkyWire.Reporting.Models;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace SkyWire.Reporting.DataAccess
{
    public interface IReportOrderRepository : IReportRepository<Order>
    {
        Task<IEnumerable<string>> ExistsAsync(IEnumerable<string> orderIds);
    }
}
