using Shouldly;
using SkyWire.Reporting.Models;
using SkyWire.Reporting.Tests.IntegrationTests.Helpers;
using System;
using System.Collections.Generic;
using System.Text;
using Xunit;

namespace SkyWire.Reporting.Tests.IntegrationTests
{
    public class GiftCardSalesRevenueTypeTests
    {
        private const string SALE_ID_1 = "6ebab90d-0aff-4c71-81ea-6844aca3f47d";
        private const string SALE_ID_2 = "6880468c-dc65-4804-adc8-c1af03882ad4";

        private readonly DbHelper _sqlDatabaseHelper;

        public GiftCardSalesRevenueTypeTests()
        {
            _sqlDatabaseHelper = new DbHelper();
        }

        [Fact(Skip = "Waiting for Integration Tests in CI to get fixed.")]
        public void Gift_Card_Sale_Should_Have_Revenue_Type()
        {
            var saleCountSql = new StringBuilder()
                .Append($"SELECT COUNT([{nameof(Sale.Id)}]) FROM {TableNameConstants.REPORT_SALES} WHERE [{nameof(Sale.Id)}] = '{SALE_ID_1}'")
                .Append($" AND [{nameof(Sale.RevenueTypeName)}] = 'Gift Card'")
                .ToString();

            var saleCountAfter = Convert.ToInt32(_sqlDatabaseHelper.ExecuteSqlScalar(saleCountSql));

            saleCountAfter.ShouldBe(1);
        }

        [Fact(Skip = "Waiting for Integration Tests in CI to get fixed.")]
        public void Non_Gift_Card_Sale_Should_Have_Same_Revenue_Type()
        {
            var saleCountSql = new StringBuilder()
                .Append($"SELECT COUNT([{nameof(Sale.Id)}]) FROM {TableNameConstants.REPORT_SALES} WHERE [{nameof(Sale.Id)}] = '{SALE_ID_2}'")
                .Append($" AND [{nameof(Sale.RevenueTypeName)}] = 'Food'")
                .ToString();

            var saleCountAfter = Convert.ToInt32(_sqlDatabaseHelper.ExecuteSqlScalar(saleCountSql));

            saleCountAfter.ShouldBe(1);
        }
    }
}
