using System;
using System.Collections.Generic;
using System.Data;
using System.Data.SqlClient;
using System.Linq;

namespace SkyWire.Reporting.Tests.IntegrationTests.Helpers
{
    public class DbHelper
    {
        private const string CONNECTION_STRING = "data source=db;initial catalog=SkyWireReporting;Integrated security=false;User Id=sa;Password=P@ssw0rd1;MultipleActiveResultSets=false;App=EntityFramework";
        public object ExecuteSqlScalar(string sql)
        {
            using (var connection = new SqlConnection(Environment.GetEnvironmentVariable(nameof(CONNECTION_STRING)) ?? CONNECTION_STRING))
            {
                connection.Open();
                var cmd = new SqlCommand
                {
                    Connection = connection,
                    CommandType = CommandType.Text,
                    CommandText = sql,
                };

                return cmd.ExecuteScalar();
            }
        }

        public void ExecuteSqlNonQuery(string sql)
        {
            using (var connection = new SqlConnection(Environment.GetEnvironmentVariable(nameof(CONNECTION_STRING)) ?? CONNECTION_STRING))
            {
                connection.Open();
                var cmd = new SqlCommand
                {
                    Connection = connection,
                    CommandType = CommandType.Text,
                    CommandText = sql,
                };

                cmd.ExecuteNonQuery();
            }
        }

        public DataTable ExecuteStoredProcedure(string name, IEnumerable<SqlParameter> parameters)
        {
            using (var connection = new SqlConnection(Environment.GetEnvironmentVariable(nameof(CONNECTION_STRING)) ?? CONNECTION_STRING))
            {
                connection.Open();
                var cmd = new SqlCommand
                {
                    Connection = connection,
                    CommandType = CommandType.StoredProcedure,
                    CommandText = name,
                };

                cmd.Parameters.AddRange(parameters.ToArray());

                var dataReader = cmd.ExecuteReader();
                var dataTable = new DataTable();
                dataTable.Load(dataReader);

                return dataTable;
            }
        }
    }
}
