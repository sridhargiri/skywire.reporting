using System;

namespace SkyWire.Reporting.Pipelines.Pos
{
    internal static class PosHelpers
    {
        public static DateTime GetBusinessDate(this DateTime sourceDateTime, DateTime businessStartTime) =>
            businessStartTime.TimeOfDay > sourceDateTime.TimeOfDay
                ? sourceDateTime.AddDays(-1).Date
                : sourceDateTime.Date;
    }
}
