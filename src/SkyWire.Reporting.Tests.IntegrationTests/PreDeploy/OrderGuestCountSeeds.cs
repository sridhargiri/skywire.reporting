using SkyWire.Reporting.Tests.IntegrationTests.Helpers;
using System;
using System.Collections.Generic;
using System.Text;
using Xunit;
using AutoFixture;
using SkyWire.Reporting.Models;
using System.Linq;
using Shouldly;

namespace SkyWire.Reporting.Tests.IntegrationTests.PreDeploy
{
    public class OrderGuestCountSeeds
    {
        private readonly DbHelper _sqlDatabaseHelper;
        private readonly DictionaryBuilder _dictionaryBuilder;

        private readonly Order _mockOrder;
        private readonly IDictionary<string, object> _mockOrderSqlMapping;

        private readonly Check _mockCheck1;
        private readonly IDictionary<string, object> _mockCheck1SqlMapping;

        private readonly Check _mockCheck2;
        private readonly IDictionary<string, object> _mockCheck2SqlMapping;

        public OrderGuestCountSeeds()
        {
            _sqlDatabaseHelper = new DbHelper();
            _dictionaryBuilder = new DictionaryBuilder();

            var fixture = new Fixture();

            const string ORDER_ID = "4d5c4898-36fa-4356-9599-09a89779df6b";
            const string CHECK_ID_1 = "68c8f3f1-4abf-453f-b009-a95b104ae98f";
            const string CHECK_ID_2 = "81cfaac7-9318-48d6-9a9c-1cb1244807ea";

            _mockOrder = fixture
                .Build<Order>()
                .With(x => x.Id, Guid.Parse(ORDER_ID))
                .Without(x => x.Checks)
                .Create();

            _mockCheck1 = fixture
                .Build<Check>()
                .With(x => x.Id, Guid.Parse(CHECK_ID_1))
                .With(x => x.OrderId, Guid.Parse(ORDER_ID))
                .With(x => x.GuestsCount, 1)
                .Without(x => x.Order)
                .Without(x => x.Accounts)
                .Without(x => x.Payments)
                .Without(x => x.Sales)
                .Create();

            _mockCheck2 = fixture
                .Build<Check>()
                .With(x => x.Id, Guid.Parse(CHECK_ID_2))
                .With(x => x.OrderId, Guid.Parse(ORDER_ID))
                .With(x => x.GuestsCount, 1)
                .Without(x => x.Order)
                .Without(x => x.Accounts)
                .Without(x => x.Payments)
                .Without(x => x.Sales)
                .Create();

            _mockOrderSqlMapping = _dictionaryBuilder
                .CreateFrom(_mockOrder)
                .IncludeAs(o => o.Id, o => o.Id.ToString())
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

            var mockCheckMappings = new Check[] { _mockCheck1, _mockCheck2 }
                .Select(mc =>
                {
                    return _dictionaryBuilder
                        .CreateFrom(mc)
                        .IncludeAs(c => c.Id, c=> c.Id.ToString())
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
                })
                .ToList();

            _mockCheck1SqlMapping = mockCheckMappings[0];
            _mockCheck2SqlMapping = mockCheckMappings[1];
        }

        [Fact(Skip = "Waiting for Integration Tests in CI to get fixed.")]
        [Trait("Category", "PreDeploy")]
        public void Seed_Order_Checks_With_Guest_Count()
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
                    .SqlParameters(_mockCheck1SqlMapping.Keys)
                    .SqlValues(_mockCheck1SqlMapping.Values)
                    .ToString());

            _sqlDatabaseHelper.ExecuteSqlNonQuery(
                new StringBuilder()
                    .SqlInsert(TableNameConstants.REPORT_CHECKS)
                    .SqlParameters(_mockCheck2SqlMapping.Keys)
                    .SqlValues(_mockCheck2SqlMapping.Values)
                    .ToString());

            const string ORDER_ID = "4d5c4898-36fa-4356-9599-09a89779df6b";
            const string CHECK_ID_1 = "68c8f3f1-4abf-453f-b009-a95b104ae98f";
            const string CHECK_ID_2 = "81cfaac7-9318-48d6-9a9c-1cb1244807ea";

            var seededOrderSql = new StringBuilder()
                .Append($"SELECT COUNT([{nameof(Order.Id)}]) FROM {TableNameConstants.REPORT_ORDERS} WHERE [{nameof(Order.Id)}] = '{ORDER_ID}'")
                .ToString();

            var seededOrderGuestSql = new StringBuilder()
                .Append($"SELECT [{nameof(Order.GuestsCount)}] FROM {TableNameConstants.REPORT_ORDERS} WHERE [{nameof(Order.Id)}] = '{ORDER_ID}'")
                .ToString();

            var seededOrderCount = Convert.ToInt32(_sqlDatabaseHelper.ExecuteSqlScalar(seededOrderSql));
            var seededOrderGuestCount = Convert.ToInt32(_sqlDatabaseHelper.ExecuteSqlScalar(seededOrderGuestSql));

            seededOrderCount.ShouldBe(1);
            seededOrderGuestCount.ShouldBe(0);

            var seededCheckSql = new StringBuilder()
                .Append($"SELECT COUNT([{nameof(Check.Id)}]) FROM {TableNameConstants.REPORT_CHECKS} WHERE [{nameof(Check.Id)}] = '{CHECK_ID_1}'")
                .Append($" OR [{nameof(Check.Id)}] = '{CHECK_ID_2}'")
                .ToString();

            var seededCheck1GuestCountSql = new StringBuilder()
                .Append($"SELECT [{nameof(Check.GuestsCount)}] FROM {TableNameConstants.REPORT_CHECKS} WHERE [{nameof(Check.Id)}] = '{CHECK_ID_1}'")
                .ToString();

            var seededCheck2GuestCountSql = new StringBuilder()
                .Append($"SELECT [{nameof(Check.GuestsCount)}] FROM {TableNameConstants.REPORT_CHECKS} WHERE [{nameof(Check.Id)}] = '{CHECK_ID_2}'")
                .ToString();

            var seededCheckCount = Convert.ToInt32(_sqlDatabaseHelper.ExecuteSqlScalar(seededCheckSql));
            var seededCheck1GuestCount = Convert.ToInt32(_sqlDatabaseHelper.ExecuteSqlScalar(seededCheck1GuestCountSql));
            var seededCheck2GuestCount = Convert.ToInt32(_sqlDatabaseHelper.ExecuteSqlScalar(seededCheck2GuestCountSql));

            seededCheckCount.ShouldBe(2);
            seededCheck1GuestCount.ShouldBe(1);
            seededCheck2GuestCount.ShouldBe(1);
        }
    }
}
