using Shouldly;
using SkyWire.Reporting.Tests.IntegrationTests.Helpers;
using System.Text;
using Xunit;

namespace SkyWire.Reporting.Tests.IntegrationTests.Checks
{
    public class CheckCountTests
    {
        private readonly DbHelper _sqlDatabaseHelper;

        public CheckCountTests()
        {
            _sqlDatabaseHelper = new DbHelper();
        }

        [Fact(Skip = "Waiting for Integration Tests in CI to get fixed.")]
        public void Check_Count_Should_Be_One_For_Non_Reopened_Order()
        {
            var sql = new StringBuilder()
                .AppendLine("SELECT [Count]")
                .AppendLine("FROM [Report].[Checks]")
                .AppendLine("WHERE [Id] = '7b3e3d42-2fc1-4bad-bd2e-a9d988f7f7b4'")
                .ToString();

            _sqlDatabaseHelper
                .ExecuteSqlScalar(sql)
                .ShouldBe(1);
        }

        [Fact(Skip = "Waiting for Integration Tests in CI to get fixed.")]
        public void Check_Count_Should_Be_Negative_One_For_Reopened_Order()
        {
            var sql = new StringBuilder()
                .AppendLine("SELECT [Count]")
                .AppendLine("FROM [Report].[Checks]")
                .AppendLine("WHERE [Id] = 'c62d202e-ab53-45ea-b263-4d87e1a98493'")
                .ToString();

            _sqlDatabaseHelper
                .ExecuteSqlScalar(sql)
                .ShouldBe(-1);
        }
    }
}
