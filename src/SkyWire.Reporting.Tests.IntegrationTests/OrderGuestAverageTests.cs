using System;
using System.Collections.Generic;
using System.Data.SqlClient;
using System.Text;
using Shouldly;
using SkyWire.Reporting.Models;
using SkyWire.Reporting.Tests.IntegrationTests.Helpers;
using Xunit;

namespace SkyWire.Reporting.Tests.IntegrationTests
{
    public class OrderGuestAverageTests
    {
        private readonly DbHelper _sqlDatabaseHelper;

        public OrderGuestAverageTests()
        {
            _sqlDatabaseHelper = new DbHelper();
        }

        [Fact(Skip = "Waiting for Integration Tests in CI to get fixed.")]
        public void Master_Sales_Report_Snapshot_Guest_Average_Should_Be_NetSalesTotal_Divided_By_GuestsCount()
        {
            var sqlParams = new List<SqlParameter>
            {
                new SqlParameter("OrganizationId", "8e04930e-803e-49a9-9dfd-d7518665892e"),
                new SqlParameter("OrganizationTier", 1),
                new SqlParameter("DateRangeKey", "Today"),
                new SqlParameter("StartDate", DBNull.Value),
                new SqlParameter("EndDate", DBNull.Value),
                new SqlParameter("SiteIds", DBNull.Value),
                new SqlParameter("RevenueCenterIds", DBNull.Value),
                new SqlParameter("UserIds", DBNull.Value),
                new SqlParameter("TerminalIds", DBNull.Value)
            };

            var dataTable = _sqlDatabaseHelper.ExecuteStoredProcedure("MasterSalesReportSnapshotSummary", sqlParams);
            var guestAverage = dataTable.Rows[0]["GuestAverage"];

            guestAverage.ShouldBe(3.33);
        }
    }
}
