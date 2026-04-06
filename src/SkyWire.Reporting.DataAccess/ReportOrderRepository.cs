using System;
using SkyWire.Reporting.Common;
using SkyWire.Reporting.Models;
using System.Collections.Generic;
using System.Data.Entity;
using System.Data.Entity.Validation;
using System.Linq;
using System.Threading.Tasks;
using log4net;

namespace SkyWire.Reporting.DataAccess
{
    public class ReportOrderRepository : IReportOrderRepository 
    {
        private static readonly ILog Log = LogManager.GetLogger(System.Reflection.MethodBase.GetCurrentMethod().DeclaringType);
        
        public async Task AddAllAsync(IEnumerable<Order> orders)
        {
            try
            {
                var uniqueOrders = orders
                     .OrderByDescending(o => o.CreatedDateTime)
                     .DistinctBy(o => o.ObjectId)
                     .ToList();

                using (var reportingContext = new ReportingContext())
                {
                    foreach (var order in uniqueOrders)
                    {
                        // Check if order already exists.
                        var existingOrder = reportingContext.Orders.SingleOrDefault(o => o.ObjectId == order.ObjectId);

                        // If an order already exists remove it from the context.
                        if (existingOrder != null)
                            reportingContext.Orders.Remove(existingOrder);

                        // Add new order.
                        reportingContext.Orders.Add(order);
                    }

                    await reportingContext.SaveChangesAsync();
                }
            }
            catch (DbEntityValidationException exception)
            {
                Log.Error(exception);

                try
                {
                    foreach (var validationError in exception.EntityValidationErrors)
                    {
                        // Log the entity type that failed validation
                        Log.Error($"Entity of type {validationError.Entry.Entity.GetType().Name} in state {validationError.Entry.State} has validation errors:");

                        // Loop through each validation error and log the error details
                        foreach (var error in validationError.ValidationErrors)
                        {
                            Log.Error($"- Property: {error.PropertyName}, Error: {error.ErrorMessage}");
                        }
                    }
                }
                catch (Exception ex)
                {
                    Log.Error(ex);
                }

                throw;
            }
        }

        public async Task<IEnumerable<string>> ExistsAsync(IEnumerable<string> orderIds)
        {
            using (var reportingContext = new ReportingContext())
            {
                var currentOrderIds = orderIds.ToList();

                return await reportingContext.Orders
                    .Where(o => currentOrderIds.Contains(o.ObjectId))
                    .Select(o => o.ObjectId)
                    .ToListAsync();
            }
        }
    }
}
