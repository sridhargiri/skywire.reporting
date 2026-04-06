using System.Collections.Generic;
using System.Threading.Tasks;
using SkyWire.Reporting.Models;

namespace SkyWire.Reporting.DataAccess
{
    public interface IReportTipRepository : IReportRepository<Tip>
    {
        Task DeleteAllAsync(IEnumerable<Tip> tips);
    }
}
