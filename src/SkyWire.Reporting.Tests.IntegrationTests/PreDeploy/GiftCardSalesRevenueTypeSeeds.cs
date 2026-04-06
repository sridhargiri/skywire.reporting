using AutoFixture;
using Shouldly;
using SkyWire.Reporting.Models;
using SkyWire.Reporting.Tests.IntegrationTests.Helpers;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using Xunit;

namespace SkyWire.Reporting.Tests.IntegrationTests.PreDeploy
{
    public class GiftCardSalesRevenueTypeSeeds
    {
        private const string ORDER_ID = "fa417f5b-acd8-4aed-9531-c653736408ed";
        private const string CHECK_ID = "bfcc3e30-4db2-44f6-b646-e891de813c8f";
        private const string SALE_ID_1 = "6ebab90d-0aff-4c71-81ea-6844aca3f47d";
        private const string SALE_ID_2 = "6880468c-dc65-4804-adc8-c1af03882ad4";

        private readonly DbHelper _sqlDatabaseHelper;
        private readonly DictionaryBuilder _dictionaryBuilder;

        private readonly Order _mockOrder;
        private readonly IDictionary<string, object> _mockOrderSqlMapping;

        private readonly Check _mockCheck;
        private readonly IDictionary<string, object> _mockCheckSqlMapping;

        private readonly Sale _mockSale1;
        private readonly IDictionary<string, object> _mockSale1SqlMapping;

        private readonly Sale _mockSale2;
        private readonly IDictionary<string, object> _mockSale2SqlMapping;

        public GiftCardSalesRevenueTypeSeeds()
        {
            _sqlDatabaseHelper = new DbHelper();
            _dictionaryBuilder = new DictionaryBuilder();

            var fixture = new Fixture();

            _mockOrder = fixture
                .Build<Order>()
                .With(x => x.Id, Guid.Parse(ORDER_ID))
                .Without(x => x.Checks)
                .Create();

            _mockCheck = fixture
                .Build<Check>()
                .With(x => x.Id, Guid.Parse(CHECK_ID))
                .With(x => x.OrderId, Guid.Parse(ORDER_ID))
                .With(x => x.GuestsCount, 1)
                .Without(x => x.Order)
                .Without(x => x.Accounts)
                .Without(x => x.Payments)
                .Without(x => x.Sales)
                .Create();

            _mockSale1 = fixture
                .Build<Sale>()
                .With(x => x.Id, Guid.Parse(SALE_ID_1))
                .With(x => x.CheckId, Guid.Parse(CHECK_ID))
                .With(x => x.RevenueTypeName, "Not Configured")
                .With(x => x.SaleType, "GiftCard")
                .Without(x => x.Check)
                .Without(x => x.Discounts)
                .Without(x => x.Gratuities)
                .Without(x => x.ServiceCharges)
                .Without(x => x.Taxes)
                .Create();

            _mockSale2 = fixture
                .Build<Sale>()
                .With(x => x.Id, Guid.Parse(SALE_ID_2))
                .With(x => x.CheckId, Guid.Parse(CHECK_ID))
                .With(x => x.RevenueTypeName, "Food")
                .With(x => x.SaleType, "Product")
                .Without(x => x.Check)
                .Without(x => x.Discounts)
                .Without(x => x.Gratuities)
                .Without(x => x.ServiceCharges)
                .Without(x => x.Taxes)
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

            var mockSaleMappings = new Sale[] { _mockSale1, _mockSale2 }
                .Select(ms =>
                {
                    return _dictionaryBuilder
                        .CreateFrom(ms)
                        .IncludeAs(s => s.Id, s => s.Id.ToString())
                        .IncludeAs(s => s.CheckId, s => s.CheckId.ToString())
                        .Include(s => s.Amount)
                        .Include(s => s.ApplicationId)
                        .Include(s => s.ApplicationName)
                        .Include(s => s.AuthorizedByFirstName)
                        .Include(s => s.AuthorizedByLastName)
                        .Include(s => s.AuthorizedByUserName)
                        .IncludeAs(s => s.BusinessDate, s => s.BusinessDate.ToString())
                        .Include(s => s.Cost)
                        .IncludeAs(s => s.CreatedDateTime, s => s.CreatedDateTime.ToString())
                        .Include(s => s.FirstName)
                        .Include(s => s.GrossSales)
                        .IncludeAs(s => s.IsNonSalesRevenue, s => Convert.ToInt32(s.IsNonSalesRevenue))
                        .Include(s => s.LastName)
                        .IncludeAs(s => s.LocalCreatedDateTime, s => s.LocalCreatedDateTime.ToString())
                        .Include(s => s.NetSales)
                        .Include(s => s.ObjectId)
                        .Include(s => s.OriginalAmount)
                        .Include(s => s.PriceLevelName)
                        .Include(s => s.ProductGroupName)
                        .Include(s => s.ProductName)
                        .Include(s => s.Quantity)
                        .Include(s => s.RevenueTypeName)
                        .Include(s => s.SaleStatus)
                        .Include(s => s.SaleType)
                        .Include(s => s.TerminalName)
                        .Include(s => s.TerminalObjectId)
                        .Include(s => s.UserName)
                        .Include(s => s.UserObjectId)
                        .Include(s => s.EnterpriseName)
                        .Include(s => s.EnterpriseObjectId)
                        .Include(s => s.SiteName)
                        .Include(s => s.SiteObjectId)
                        .Include(s => s.RevenueCenterName)
                        .Include(s => s.RevenueCenterObjectId)
                        .Build();
                })
                .ToList();

            _mockSale1SqlMapping = mockSaleMappings[0];
            _mockSale2SqlMapping = mockSaleMappings[1];
        }

        [Fact(Skip = "Waiting for Integration Tests in CI to get fixed.")]
        [Trait("Category", "PreDeploy")]
        public void Seed_Gift_Card_Sales()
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

            _sqlDatabaseHelper.ExecuteSqlNonQuery(
                new StringBuilder()
                    .SqlInsert(TableNameConstants.REPORT_SALES)
                    .SqlParameters(_mockSale1SqlMapping.Keys)
                    .SqlValues(_mockSale1SqlMapping.Values)
                    .ToString());

            _sqlDatabaseHelper.ExecuteSqlNonQuery(
                new StringBuilder()
                    .SqlInsert(TableNameConstants.REPORT_SALES)
                    .SqlParameters(_mockSale2SqlMapping.Keys)
                    .SqlValues(_mockSale2SqlMapping.Values)
                    .ToString());

            Assert.True(true);
        }
    }
}
