using Shouldly;
using SkyWire.Reporting.Models;
using SkyWire.Reporting.Tests.IntegrationTests.Helpers;
using System;
using System.Text;
using Xunit;

namespace SkyWire.Reporting.Tests.IntegrationTests
{
    public class ReportingDatabaseIntegrationTests
    {
        private readonly DbHelper _sqlDatabaseHelper;

        public ReportingDatabaseIntegrationTests()
        {
            _sqlDatabaseHelper = new DbHelper();
        }

        [Fact(Skip = "Waiting for Integration Tests in CI to get fixed.")]
        public void Deleting_Order_Should_Cascade_Delete_Sale()
        {
            const string ORDER_ID = "4d5c4898-36fa-4356-9599-09a89779df6b";
            const string CHECK_ID = "68c8f3f1-4abf-453f-b009-a95b104ae98f";

            var orderCountSql = new StringBuilder()
                .Append($"SELECT COUNT([{nameof(Order.Id)}]) FROM [Report].[Orders] WHERE [{nameof(Order.Id)}] = '{ORDER_ID}'")
                .ToString();

            var checkCountSql = new StringBuilder()
                .Append($"SELECT COUNT([{nameof(Check.Id)}]) FROM [Report].[Checks] WHERE [{nameof(Check.Id)}] = '{CHECK_ID}'")
                .ToString();

            var saleCountSql = new StringBuilder()
                .Append($"SELECT COUNT([{nameof(Sale.Id)}]) FROM [Report].[Sales] WHERE [{nameof(Sale.CheckId)}] = '{CHECK_ID}'")
                .ToString();

            var orderCountBefore = Convert.ToInt32(_sqlDatabaseHelper.ExecuteSqlScalar(orderCountSql));
            var checkCountBefore = Convert.ToInt32(_sqlDatabaseHelper.ExecuteSqlScalar(checkCountSql));
            var saleCountBefore = Convert.ToInt32(_sqlDatabaseHelper.ExecuteSqlScalar(saleCountSql));

            var sqlDelete = new StringBuilder()
                .Append($"DELETE FROM [Report].[Orders] WHERE [{nameof(Order.Id)}] = '{ORDER_ID}'")
                .ToString();
            _sqlDatabaseHelper.ExecuteSqlNonQuery(sqlDelete);

            var orderCountAfter = Convert.ToInt32(_sqlDatabaseHelper.ExecuteSqlScalar(orderCountSql));
            var checkCountAfter = Convert.ToInt32(_sqlDatabaseHelper.ExecuteSqlScalar(checkCountSql));
            var saleCountAfter = Convert.ToInt32(_sqlDatabaseHelper.ExecuteSqlScalar(saleCountSql));

            orderCountBefore.ShouldBe(1);
            checkCountBefore.ShouldBe(1);
            saleCountBefore.ShouldBe(1);
            orderCountAfter.ShouldBe(0);
            checkCountAfter.ShouldBe(0);
            saleCountAfter.ShouldBe(0);
        }

        [Fact(Skip = "Waiting for Integration Tests in CI to get fixed.")]
        public void Events_Table_Exists()
        {
            const string action = "integration-test";

            var eventTableSql = new StringBuilder()
                .Append($"SELECT COUNT([{nameof(Event.Action)}]) FROM [Report].[Events] WHERE [{nameof(Event.Action)}] = '{action}'")
                .ToString();
            var eventTableCount = _sqlDatabaseHelper.ExecuteSqlScalar(eventTableSql);

            eventTableCount.ShouldBe(1);
        }
    }
}