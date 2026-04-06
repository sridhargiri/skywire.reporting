using SkyWire.Reporting.Models;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace SkyWire.Reporting.DataAccess
{
    public interface IReportRepository<T>
    {
        Task AddAllAsync(IEnumerable<T> entity);
    }
}
