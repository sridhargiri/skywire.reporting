using SkyWire.Reporting.Models;
using SkyWire.Reporting.Tests.IntegrationTests.Helpers;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using Xunit;

namespace SkyWire.Reporting.Tests.IntegrationTests.PreDeploy
{
    public class CheckCountSeeds
    {
        private readonly DbHelper _sqlDatabaseHelper;
        private readonly IDictionary<string, string> _mockNonReopenedOrder;
        private readonly IDictionary<string, string> _mockNonReopenedCheck;
        private readonly IDictionary<string, string> _mockReopenedOrder;
        private readonly IDictionary<string, string> _mockReopenedCheck;

        public CheckCountSeeds()
        {
            _sqlDatabaseHelper = new DbHelper();
            _mockNonReopenedOrder = new Dictionary<string, string>
            {
                [nameof(Order.Id)] = "'7422b265-615b-40d6-834b-2400d36ddde6'",
                [nameof(Order.Number)] = "0",
                [nameof(Order.TerminalObjectId)] = "' '",
                [nameof(Order.TerminalName)] = "' '",
                [nameof(Order.EnterpriseObjectId)] = "' '",
                [nameof(Order.EnterpriseName)] = "' '",
                [nameof(Order.RevenueCenterObjectId)] = "' '",
                [nameof(Order.RevenueCenterName)] = "' '",
                [nameof(Order.SiteObjectId)] = "' '",
                [nameof(Order.SiteName)] = "' '",
                [nameof(Order.CreatedDateTime)] = "'2019-12-11 00:48:04.3870217'",
                [nameof(Order.TimeZone)] = "' '",
                [nameof(Order.BusinessDate)] = "'2019-12-11 00:48:04.3870217'",
                [nameof(Order.ObjectId)] = "' '",
                [nameof(Order.LocalCreatedDateTime)] = "' '",
                [nameof(Order.ApplicationId)] = "' '",
                [nameof(Order.ApplicationName)] = "' '",
            };

            _mockReopenedOrder = _mockNonReopenedOrder.ToDictionary(k => k.Key, v => v.Value);
            _mockReopenedOrder[nameof(Order.Id)] = "'c62d202e-ab53-45ea-b263-4d87e1a98493'";
            _mockReopenedOrder.Add(nameof(Order.ChildOrderObjectId), $"'{Guid.NewGuid()}'");
            _mockReopenedOrder.Add(nameof(Order.ParentOrderObjectId), $"'{Guid.NewGuid()}'");

            _mockNonReopenedCheck = new Dictionary<string, string>
            {
                [nameof(Check.Id)] = "'7b3e3d42-2fc1-4bad-bd2e-a9d988f7f7b4'",
                [nameof(Check.Number)] = "0",
                [nameof(Check.GuestsCount)] = "0",
                [nameof(Check.OrderId)] = "'7422b265-615b-40d6-834b-2400d36ddde6'",
                [nameof(Check.OpenDateTime)] = "' '",
                [nameof(Check.ClosedDateTime)] = "' '",
                [nameof(Check.PaymentsTotal)] = "0",
                [nameof(Check.NetSalesTotal)] = "0",
                [nameof(Check.GrossSalesTotal)] = "0",
                [nameof(Check.DiscountsTotal)] = "0",
                [nameof(Check.CompsTotal)] = "0",
                [nameof(Check.VoidsTotal)] = "0",
                [nameof(Check.VoidsCount)] = "0",
                [nameof(Check.AutoGratuitiesTotal)] = "0",
                [nameof(Check.AutoGratuitiesCount)] = "0",
                [nameof(Check.ManualGratuitiesTotal)] = "0",
                [nameof(Check.ManualGratuitiesCount)] = "0",
                [nameof(Check.ServiceChargesTotal)] = "0",
                [nameof(Check.ServiceChargesCount)] = "0",
                [nameof(Check.ServiceChargeTaxesTotal)] = "0",
                [nameof(Check.ServiceChargeTaxesCount)] = "0",
                [nameof(Check.ExclusiveTaxesTotal)] = "0",
                [nameof(Check.ExclusiveTaxesCount)] = "0",
                [nameof(Check.InclusiveTaxesTotal)] = "0",
                [nameof(Check.InclusiveTaxesCount)] = "0",
                [nameof(Check.AllTaxTotals)] = "0",
                [nameof(Check.TipsTotal)] = "0",
                [nameof(Check.AllGratuityTotals)] = "0",
                [nameof(Check.IsNonSalesRevenueTotal)] = "0",
                [nameof(Check.SalesCount)] = "0",
                [nameof(Check.UserName)] = "' '",
                [nameof(Check.FirstName)] = "' '",
                [nameof(Check.LastName)] = "' '",
                [nameof(Check.IsRefund)] = "0",
                [nameof(Check.BusinessDate)] = "'2019-12-11 00:48:04.3870217'",
                [nameof(Check.UserObjectId)] = "' '",
                [nameof(Check.AllTaxesCount)] = "0",
                [nameof(Check.ObjectId)] = "' '",
                [nameof(Check.LocalClosedDateTime)] = "'2019-12-11 00:48:04.3870217'",
                [nameof(Check.LocalOpenDateTime)] = "'2019-12-11 00:48:04.3870217'",
                [nameof(Check.DiscountsCount)] = "0",
                [nameof(Check.CompsCount)] = "0",
                [nameof(Check.OrderType)] = "0",
            };
            _mockReopenedCheck = _mockNonReopenedCheck.ToDictionary(k => k.Key, v => v.Value);
            _mockReopenedCheck[nameof(Check.Id)] = "'c62d202e-ab53-45ea-b263-4d87e1a98493'";
        }

        [Fact(Skip = "Waiting for Integration Tests in CI to get fixed.")]
        [Trait("Category", "PreDeploy")]
        public void Populate_Checks_Table_With_Check_Count_Tests()
        {
            _sqlDatabaseHelper.ExecuteSqlNonQuery(
                new StringBuilder()
                    .SqlInsert("[Report].[Orders]")
                    .SqlParameters(_mockNonReopenedOrder.Keys)
                    .SqlValues(_mockNonReopenedOrder.Values)
                    .ToString());

            _sqlDatabaseHelper.ExecuteSqlNonQuery(
                new StringBuilder()
                    .SqlInsert("[Report].[Checks]")
                    .SqlParameters(_mockNonReopenedCheck.Keys)
                    .SqlValues(_mockNonReopenedCheck.Values)
                    .ToString());

            _sqlDatabaseHelper.ExecuteSqlNonQuery(
                new StringBuilder()
                    .SqlInsert("[Report].[Orders]")
                    .SqlParameters(_mockReopenedOrder.Keys)
                    .SqlValues(_mockReopenedOrder.Values)
                    .ToString());

            _sqlDatabaseHelper.ExecuteSqlNonQuery(
                new StringBuilder()
                    .SqlInsert("[Report].[Checks]")
                    .SqlParameters(_mockReopenedCheck.Keys)
                    .SqlValues(_mockReopenedCheck.Values)
                    .ToString());

            Assert.True(true);
        }
    }
}
