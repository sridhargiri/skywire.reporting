using SkyWire.Reporting.Models;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace SkyWire.Reporting.DataAccess
{
    public class NoSaleRepository : IReportRepository<NoSale>
    {
        public async Task AddAllAsync(IEnumerable<NoSale> entity)
        {
            using (var context = new ReportingContext())
            {
                foreach(var noSale in entity)
                {
                    context.NoSales.Add(noSale);
                }

                await context.SaveChangesAsync();
            }
        }
    }
}
