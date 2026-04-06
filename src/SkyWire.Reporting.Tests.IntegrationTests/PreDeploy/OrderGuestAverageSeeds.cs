using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using AutoFixture;
using Shouldly;
using SkyWire.Reporting.Models;
using SkyWire.Reporting.Tests.IntegrationTests.Helpers;
using Xunit;

namespace SkyWire.Reporting.Tests.IntegrationTests.PreDeploy
{
    public class OrderGuestAverageSeeds
    {
        private readonly DbHelper _sqlDatabaseHelper;
        private readonly DictionaryBuilder _dictionaryBuilder;
        private readonly Order _mockOrder;
        private readonly Check _mockCheck;
        private readonly IDictionary<string, object> _mockOrderSqlMapping;
        private readonly IDictionary<string, object> _mockCheckSqlMapping;

        const string ORDER_ID = "593a7dfa-d4d6-429c-ad46-9e0178e670a6";
        const string CHECK_ID = "6264eb8e-ce42-4f71-bd59-29aec46d90da";
        const string ENTERPRISE_ID = "8e04930e-803e-49a9-9dfd-d7518665892e";

        public OrderGuestAverageSeeds()
        {
            _sqlDatabaseHelper = new DbHelper();
            _dictionaryBuilder = new DictionaryBuilder();

            var fixture = new Fixture();

            _mockOrder = fixture
                .Build<Order>()
                .With(o => o.Id, Guid.Parse(ORDER_ID))
                .With(o => o.GuestsCount, 3)
                .With(o => o.EnterpriseObjectId, ENTERPRISE_ID)
                .With(o => o.BusinessDate, DateTime.Today)
                .Without(o => o.Checks)
                .Create();

            _mockCheck = fixture
                .Build<Check>()
                .With(c => c.Id, Guid.Parse(CHECK_ID))
                .With(c => c.OrderId, Guid.Parse(ORDER_ID))
                .With(c => c.NetSalesTotal, 10)
                .With(c => c.BusinessDate, DateTime.Today)
                .Without(c => c.Order)
                .Without(c => c.Accounts)
                .Without(c => c.Payments)
                .Without(c => c.Sales)
                .Create();
 
            _mockOrderSqlMapping = _dictionaryBuilder
                .CreateFrom(_mockOrder)
                .IncludeAs(o => o.Id, o => o.Id.ToString())
                .Include(o => o.GuestsCount)
                .Include(o => o.Number)
                .Include(o => o.TerminalObjectId)
                .Include(o => o.TerminalName)
                .Include(o => o.EnterpriseObjectId)
                .Include(o => o.EnterpriseName)
                .Include(o => o.RevenueCenterObjectId)
                .Include(o => o.RevenueCenterName)
                .Include(o => o.SiteObjectId)
                .Include(o => o.SiteName)
                .IncludeAs(o => o.CreatedDateTime, o => o.CreatedDateTime.ToString())
                .Include(o => o.TimeZone)
                .IncludeAs(o => o.BusinessDate, o => o.BusinessDate.ToString())
                .Include(o => o.ObjectId)
                .IncludeAs(o => o.LocalCreatedDateTime, o => o.LocalCreatedDateTime.ToString())
                .Include(o => o.ApplicationId)
                .Include(o => o.ApplicationName)
                .Build();

            _mockCheckSqlMapping = _dictionaryBuilder
                .CreateFrom(_mockCheck)
                .IncludeAs(c => c.Id, c => c.Id.ToString())
                .Include(c => c.Number)
                .Include(c => c.GuestsCount)
                .IncludeAs(c => c.OrderId, c => c.OrderId.ToString())
                .IncludeAs(c => c.OpenDateTime, c => c.OpenDateTime.ToString())
                .IncludeAs(c => c.ClosedDateTime, c => c.ClosedDateTime.ToString())
                .Include(c => c.PaymentsTotal)
                .Include(c => c.NetSalesTotal)
                .Include(c => c.GrossSalesTotal)
                .Include(c => c.DiscountsTotal)
                .Include(c => c.DiscountsCount)
                .Include(c => c.CompsTotal)
                .Include(c => c.CompsCount)
                .Include(c => c.VoidsTotal)
                .Include(c => c.VoidsCount)
                .Include(c => c.AutoGratuitiesTotal)
                .Include(c => c.AutoGratuitiesCount)
                .Include(c => c.ManualGratuitiesTotal)
                .Include(c => c.ManualGratuitiesCount)
                .Include(c => c.ServiceChargesTotal)
                .Include(c => c.ServiceChargesCount)
                .Include(c => c.ServiceChargeTaxesTotal)
                .Include(c => c.ServiceChargeTaxesCount)
                .Include(c => c.ExclusiveTaxesTotal)
                .Include(c => c.ExclusiveTaxesCount)
                .Include(c => c.InclusiveTaxesTotal)
                .Include(c => c.InclusiveTaxesCount)
                .Include(c => c.AllTaxTotals)
                .Include(c => c.AllTaxesCount)
                .Include(c => c.TipsTotal)
                .Include(c => c.AllGratuityTotals)
                .Include(c => c.IsNonSalesRevenueTotal)
                .Include(c => c.SalesCount)
                .Include(c => c.UserObjectId)
                .Include(c => c.UserName)
                .Include(c => c.FirstName)
                .Include(c => c.LastName)
                .IncludeAs(c => c.IsRefund, c => Convert.ToInt32(c.IsRefund))
                .IncludeAs(c => c.BusinessDate, c => c.BusinessDate.ToString())
                .IncludeAs(c => c.ObjectId, c => c.ObjectId.ToString())
                .Build();
        }

        [Fact(Skip = "Waiting for Integration Tests in CI to get fixed.")]
        [Trait("Category", "PreDeploy")]
        public void Seed_Order_Checks_With_Guest_Count_And_NetSalesTotal()
        {
            _sqlDatabaseHelper.ExecuteSqlNonQuery(
                new StringBuilder()
                    .SqlInsert(TableNameConstants.REPORT_ORDERS)
                    .SqlParameters(_mockOrderSqlMapping.Keys)
                    .SqlValues(_mockOrderSqlMapping.Values)
                    .ToString());

            _sqlDatabaseHelper.ExecuteSqlNonQuery(
                new StringBuilder()
                    .SqlInsert(TableNameConstants.REPORT_CHECKS)
                    .SqlParameters(_mockCheckSqlMapping.Keys)
                    .SqlValues(_mockCheckSqlMapping.Values)
                    .ToString());

            var seededCheckNetSalesTotalSql = new StringBuilder()
                .Append($"SELECT [{nameof(Check.NetSalesTotal)}] FROM {TableNameConstants.REPORT_CHECKS} WHERE [{nameof(Check.Id)}] = '{CHECK_ID}'")
                .ToString();

            var seededOrderGuestCountSql = new StringBuilder()
                .Append($"SELECT [{nameof(Order.GuestsCount)}] FROM {TableNameConstants.REPORT_ORDERS} WHERE [{nameof(Order.Id)}] = '{ORDER_ID}'")
                .ToString();

            var seededCheckNetSalesTotal = Convert.ToInt32(_sqlDatabaseHelper.ExecuteSqlScalar(seededCheckNetSalesTotalSql));
            var seededOrderGuestCount = Convert.ToInt32(_sqlDatabaseHelper.ExecuteSqlScalar(seededOrderGuestCountSql));

            seededCheckNetSalesTotal.ShouldBe(10);
            seededOrderGuestCount.ShouldBe(3);
        }
    }
}
