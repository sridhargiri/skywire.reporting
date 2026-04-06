using Shouldly;
using SkyWire.Reporting.Models;
using SkyWire.Reporting.Tests.IntegrationTests.Helpers;
using System;
using System.Collections.Generic;
using System.Text;
using Xunit;

namespace SkyWire.Reporting.Tests.IntegrationTests
{
    public class OrderGuestCountTests
    {
        private readonly DbHelper _sqlDatabaseHelper;

        public OrderGuestCountTests()
        {
            _sqlDatabaseHelper = new DbHelper();
        }

        [Fact(Skip = "Waiting for Integration Tests in CI to get fixed.")]
        public void Order_Guest_Count_Should_Equal_Check_Guest_Count()
        {
            const string ORDER_ID = "4d5c4898-36fa-4356-9599-09a89779df6b";
            const string CHECK_ID_1 = "68c8f3f1-4abf-453f-b009-a95b104ae98f";
            const string CHECK_ID_2 = "81cfaac7-9318-48d6-9a9c-1cb1244807ea";

            var orderGuestCountSql = new StringBuilder()
                .Append($"SELECT [{nameof(Order.GuestsCount)}] FROM {TableNameConstants.REPORT_ORDERS} WHERE [{nameof(Order.Id)}] = '{ORDER_ID}'")
                .ToString();

            var check1GuestCountSql = new StringBuilder()
                .Append($"SELECT [{nameof(Check.GuestsCount)}] FROM {TableNameConstants.REPORT_CHECKS} WHERE [{nameof(Check.Id)}] = '{CHECK_ID_1}'")
                .ToString();

            var check2GuestCountSql = new StringBuilder()
                .Append($"SELECT [{nameof(Check.GuestsCount)}] FROM {TableNameConstants.REPORT_CHECKS} WHERE [{nameof(Check.Id)}] = '{CHECK_ID_2}'")
                .ToString();

            var orderGuestCountAfter = Convert.ToInt32(_sqlDatabaseHelper.ExecuteSqlScalar(orderGuestCountSql));
            var check1GuestCountAfter = Convert.ToInt32(_sqlDatabaseHelper.ExecuteSqlScalar(check1GuestCountSql));
            var check2GuestCountAfter = Convert.ToInt32(_sqlDatabaseHelper.ExecuteSqlScalar(check2GuestCountSql));

            orderGuestCountAfter.ShouldBe(check1GuestCountAfter);

            orderGuestCountAfter.ShouldBe(check2GuestCountAfter);
        }

    }
}
