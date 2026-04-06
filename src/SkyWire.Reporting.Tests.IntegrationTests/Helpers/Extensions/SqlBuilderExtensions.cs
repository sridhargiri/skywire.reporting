using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;

namespace SkyWire.Reporting.Tests.IntegrationTests.Helpers
{
    internal static class SqlBuilderExtensions
    {
        public static StringBuilder SqlInsert(this StringBuilder stringBuilder, string tableName) =>
            stringBuilder.AppendLine($"INSERT INTO {tableName}");

        public static StringBuilder SqlParameters(this StringBuilder stringBuilder, IEnumerable<string> parameters) =>
            stringBuilder.AppendLine($"({string.Join(", ", parameters.Select(s => $"[{s}]"))})");

        public static StringBuilder SqlValues(this StringBuilder stringBuilder, IEnumerable<object> values) =>
            stringBuilder.AppendLine($"VALUES ({string.Join(", ", values.Select(s => s.GetType() == typeof(string) ? $"'{s}'" : s.ToString()))})");
    }
}
