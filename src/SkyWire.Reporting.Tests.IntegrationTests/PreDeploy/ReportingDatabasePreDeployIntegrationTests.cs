using Shouldly;
using SkyWire.Reporting.Models;
using SkyWire.Reporting.Tests.IntegrationTests.Helpers;
using System;
using System.Collections.Generic;
using System.Text;
using Xunit;

namespace SkyWire.Reporting.Tests.IntegrationTests.PreDeploy
{
    public class ReportingDatabasePreDeployIntegrationTests
    {
        private readonly DbHelper _sqlDatabaseHelper;

        public ReportingDatabasePreDeployIntegrationTests()
        {
            _sqlDatabaseHelper = new DbHelper();
        }

        [Fact(Skip = "Waiting for Integration Tests in CI to get fixed.")]
        [Trait("Category", "PreDeploy")]
        public void Seed_Generic_Organization_Test_Data()
        {
            const string APPLICATION_ID = "8f2d29e0-733d-4f7b-9482-8e1d871cbcc7";
            const string ENTERPRISE_ID = "50a6956f-7dc2-42f7-928c-86102aa88568";
            const string SITE_ID = "0160f905-f070-4cf2-bad7-6ed19003052d";
            const string REVENUE_CENTER_ID = "20abca69-554a-42ee-bbf3-694589469a5f";

            var sql = new StringBuilder()
                .AppendLine("INSERT INTO [Configuration].[RevenueCenters]")
                .AppendLine($"   ([{nameof(RevenueCenter.Id)}],")
                .AppendLine($"   [{nameof(RevenueCenter.Name)}], [{nameof(RevenueCenter.ObjectId)}],")
                .AppendLine($"   [{nameof(RevenueCenter.SiteName)}], [{nameof(RevenueCenter.SiteObjectId)}],")
                .AppendLine($"   [{nameof(RevenueCenter.EnterpriseName)}], [{nameof(RevenueCenter.EnterpriseObjectId)}],")
                .AppendLine($"   [{nameof(RevenueCenter.ApplicationName)}], [{nameof(RevenueCenter.ApplicationId)}])")
                .AppendLine("SELECT NEWID(),")
                .AppendLine($"  'Test Revenue Center', '{REVENUE_CENTER_ID}',")
                .AppendLine($"  'Test Site', '{SITE_ID}',")
                .AppendLine($"  'Test Enterprise', '{ENTERPRISE_ID}',")
                .AppendLine($"  'Test Application', '{APPLICATION_ID}'")
                .ToString();

            _sqlDatabaseHelper.ExecuteSqlNonQuery(sql);

            var sqlCount = new StringBuilder()
                .Append($"SELECT COUNT([{nameof(RevenueCenter.Id)}]) FROM [Configuration].[RevenueCenters] WHERE [{nameof(RevenueCenter.ObjectId)}] = '{REVENUE_CENTER_ID}'")
                .ToString();
            var seededRecordCount = _sqlDatabaseHelper.ExecuteSqlScalar(sqlCount);

            seededRecordCount.ShouldBe(1);
        }

        /// <summary>
        /// POS-6275 - Add integration tests for reporting
        /// </summary>
        [Fact(Skip = "Waiting for Integration Tests in CI to get fixed.")]
        [Trait("Category", "PreDeploy")]
        public void Seed_Data_For_Deleting_Order_Should_Cascade_Delete_Sale()
        {
            const string ENTERPRISE_ID = "50a6956f-7dc2-42f7-928c-86102aa88568";
            const string SITE_ID = "0160f905-f070-4cf2-bad7-6ed19003052d";
            const string REVENUE_CENTER_ID = "20abca69-554a-42ee-bbf3-694589469a5f";
            const string ORDER_ID = "4d5c4898-36fa-4356-9599-09a89779df6b";
            const string CHECK_ID = "68c8f3f1-4abf-453f-b009-a95b104ae98f";

            //Set up Order
            var terminalId = Guid
                .NewGuid()
                .ToString();

            var sqlOrder = new StringBuilder()
                .AppendLine("INSERT INTO [Report].[Orders]")
                .AppendLine($"  ([{nameof(Order.Id)}], [{nameof(Order.Number)}],")
                .AppendLine($"  [{nameof(Order.TerminalObjectId)}], [{nameof(Order.TerminalName)}],")
                .AppendLine($"  [{nameof(Order.EnterpriseObjectId)}], [{nameof(Order.EnterpriseName)}],")
                .AppendLine($"  [{nameof(Order.RevenueCenterObjectId)}], [{nameof(Order.RevenueCenterName)}],")
                .AppendLine($"  [{nameof(Order.SiteObjectId)}], [{nameof(Order.SiteName)}],")
                .AppendLine($"  [{nameof(Order.CreatedDateTime)}], [{nameof(Order.TimeZone)}], [{nameof(Order.BusinessDate)}],")
                .AppendLine($"  [{nameof(Order.ObjectId)}], [{nameof(Order.GuestsCount)}])")
                .AppendLine("VALUES")
                .AppendLine($"  ('{ORDER_ID}', 1,")
                .AppendLine($"  '{terminalId}', 'Test Terminal',")
                .AppendLine($"  '{ENTERPRISE_ID}', 'Test Enterprise',")
                .AppendLine($"  '{REVENUE_CENTER_ID}', 'Test Revenue Center',")
                .AppendLine($"  '{SITE_ID}', 'Test Site',")
                .AppendLine("  GETDATE(), 'PST', CAST(CAST(GETDATE() AS DATE) AS DATETIME2),")
                .AppendLine("  NEWID(), 0)")
                .ToString();

            _sqlDatabaseHelper.ExecuteSqlNonQuery(sqlOrder);

            //Set up Check
            var sqlCheck = new StringBuilder()
                .AppendLine("INSERT INTO [Report].[Checks]")
                .AppendLine($"  ([{nameof(Check.Id)}], [{nameof(Check.Number)}], [{nameof(Check.GuestsCount)}], [{nameof(Check.OrderId)}],")
                .AppendLine($"  [{nameof(Check.OpenDateTime)}], [{nameof(Check.ClosedDateTime)}],")
                .AppendLine($"  [{nameof(Check.PaymentsTotal)}], [{nameof(Check.NetSalesTotal)}], [{nameof(Check.GrossSalesTotal)}],")
                .AppendLine($"  [{nameof(Check.DiscountsTotal)}], [{nameof(Check.DiscountsCount)}],")
                .AppendLine($"  [{nameof(Check.CompsTotal)}], [{nameof(Check.CompsCount)}],")
                .AppendLine($"  [{nameof(Check.VoidsTotal)}], [{nameof(Check.VoidsCount)}],")
                .AppendLine($"  [{nameof(Check.AutoGratuitiesTotal)}], [{nameof(Check.AutoGratuitiesCount)}], [{nameof(Check.ManualGratuitiesTotal)}], [{nameof(Check.ManualGratuitiesCount)}],")
                .AppendLine($"  [{nameof(Check.ServiceChargesTotal)}], [{nameof(Check.ServiceChargesCount)}], [{nameof(Check.ServiceChargeTaxesTotal)}], [{nameof(Check.ServiceChargeTaxesCount)}],")
                .AppendLine($"  [{nameof(Check.ExclusiveTaxesTotal)}], [{nameof(Check.InclusiveTaxesTotal)}], [{nameof(Check.AllTaxTotals)}],")
                .AppendLine($"  [{nameof(Check.AllTaxesCount)}], [{nameof(Check.ExclusiveTaxesCount)}], [{nameof(Check.InclusiveTaxesCount)}],")
                .AppendLine($"  [{nameof(Check.TipsTotal)}], [{nameof(Check.AllGratuityTotals)}], [{nameof(Check.IsNonSalesRevenueTotal)}], [{nameof(Check.SalesCount)}],")
                .AppendLine($"  [{nameof(Check.UserObjectId)}], [{nameof(Check.UserName)}], [{nameof(Check.FirstName)}], [{nameof(Check.LastName)}],")
                .AppendLine($"  [{nameof(Check.IsRefund)}], [{nameof(Check.BusinessDate)}], [{nameof(Check.ObjectId)}]),[{nameof(Check.OrderType)}]")
                .AppendLine("VALUES")
                .AppendLine($"  ('{CHECK_ID}', 1, 1, '{ORDER_ID}',")
                .AppendLine("  DATEADD(MINUTE, -1, GETDATE()), GETDATE(),")
                .AppendLine("  12.34, 10, 12.34,")
                .AppendLine("  0, 0,")
                .AppendLine("  0, 0,")
                .AppendLine("  0, 0,")
                .AppendLine("  0, 0, 0, 0,")
                .AppendLine("  0, 0, 0, 0,")
                .AppendLine("  2.34, 0, 2.34,")
                .AppendLine("  1, 1, 0,")
                .AppendLine("  0, 0, 0, 1,")
                .AppendLine("  NEWID(), 'TestUser', 'Test', 'User',")
                .AppendLine("  0, CAST(CAST(GETDATE() AS Date) AS DATETIME2), NEWID()), 0")
                .ToString();

            _sqlDatabaseHelper.ExecuteSqlNonQuery(sqlCheck);

            //Set up Sale
            var sqlSale = new StringBuilder()
                .AppendLine("INSERT INTO [Report].[Sales]")
                .AppendLine($"  ([{nameof(Sale.Id)}], [{nameof(Sale.CheckId)}],")
                .AppendLine($"  [{nameof(Sale.Amount)}], [{nameof(Sale.Quantity)}], [{nameof(Sale.Cost)}], [{nameof(Sale.OriginalAmount)}],")
                .AppendLine($"  [{nameof(Sale.ProductName)}], [{nameof(Sale.RevenueTypeName)}],")
                .AppendLine($"  [{nameof(Sale.SaleType)}], [{nameof(Sale.SaleStatus)}], [{nameof(Sale.IsNonSalesRevenue)}], [{nameof(Sale.NetSales)}], [{nameof(Sale.GrossSales)}],")
                .AppendLine($"  [{nameof(Sale.TerminalObjectId)}], [{nameof(Sale.TerminalName)}],")
                .AppendLine($"  [{nameof(Sale.UserObjectId)}], [{nameof(Sale.UserName)}], [{nameof(Sale.FirstName)}], [{nameof(Sale.LastName)}],")
                .AppendLine($"  [{nameof(Sale.CreatedDateTime)}], [{nameof(Sale.BusinessDate)}], [{nameof(Sale.ObjectId)}])")
                .AppendLine("VALUES")
                .AppendLine($"  (NEWID(), '{CHECK_ID}',")
                .AppendLine("  10, 1, 0, 10,")
                .AppendLine("  'Test Product', 'Test Revenue Type',")
                .AppendLine("  'Test', 'None', 0, 10, 12.34,")
                .AppendLine($"  '{terminalId}', 'Test Terminal',")
                .AppendLine("  NEWID(), 'SaleUser', 'Sale', 'User',")
                .AppendLine("  GETDATE(), CAST(CAST(GETDATE() AS DATE) AS DATETIME2), NEWID())")
                .ToString();

            _sqlDatabaseHelper.ExecuteSqlNonQuery(sqlSale);

            var seededRecordSql = new StringBuilder()
                .Append($"SELECT COUNT([{nameof(Sale.Id)}]) FROM [Report].[Sales] WHERE [{nameof(Sale.CheckId)}] = '{CHECK_ID}'")
                .ToString();
            var seededRecordCount = _sqlDatabaseHelper.ExecuteSqlScalar(seededRecordSql);

            seededRecordCount.ShouldBe(1);
        }

        [Fact(Skip = "Waiting for Integration Tests in CI to get fixed.")]
        [Trait("Category", "PreDeploy")]
        public void Seed_Data_For_Event_Table_Exists()
        {
            const string action = "integration-test";
            const string applicationName = "integration-test";
            const string jsonData = "{''data'':''test data''}";
            const string jsonMetaData = "{''metadata'':''test metadata''}";

            var sqlOrder = new StringBuilder()
                .AppendLine("INSERT INTO [Report].[Events]")
                .AppendLine($"  ([{nameof(Event.Action)}], [{nameof(Event.ApplicationName)}],")
                .AppendLine($"  [{nameof(Event.Data)}], [{nameof(Event.Metadata)}],")
                .AppendLine($"  [{nameof(Event.CreatedDateTime)}], [{nameof(Event.LocalCreatedDateTime)}], [{nameof(Event.BusinessDate)}],")
                .AppendLine($"  [{nameof(Event.UserName)}], [{nameof(Event.FirstName)}], [{nameof(Event.LastName)}],")
                .AppendLine($"  [{nameof(Event.AuthorizedByUserName)}], [{nameof(Event.AuthorizedByFirstName)}], [{nameof(Event.AuthorizedByLastName)}],")
                .AppendLine($"  [{nameof(Event.Version)}])")
                .AppendLine("VALUES")
                .AppendLine($"  ('{action}', '{applicationName}',")
                .AppendLine($"  '{jsonData}', '{jsonMetaData}',")
                .AppendLine(" GETDATE(), GETDATE(), CAST(CAST(GETDATE() AS DATE) AS DATETIME2),")
                .AppendLine(" 'Test Name', 'Test', 'Name',")
                .AppendLine(" 'Authorization Name', 'Authorization', 'Name',")
                .AppendLine(" '4.25.0')")
                .ToString();

            _sqlDatabaseHelper.ExecuteSqlNonQuery(sqlOrder);

            var seededRecordSql = new StringBuilder()
                .Append($"SELECT COUNT([{nameof(Event.Action)}]) FROM [Report].[Events] WHERE [{nameof(Event.Action)}] = '{action}'")
                .ToString();
            var seededRecordCount = _sqlDatabaseHelper.ExecuteSqlScalar(seededRecordSql);

            seededRecordCount.ShouldBe(1);
        }
    }
}