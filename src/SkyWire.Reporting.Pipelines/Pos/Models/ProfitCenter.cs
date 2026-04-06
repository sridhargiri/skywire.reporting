using System;

namespace SkyWire.Reporting.Pipelines.Pos.Models
{
    public class ProfitCenter
    {
        public DateTime BusinessDayStartTime { get; set; }

        public Guid Id { get; set; }
        public Guid Property_Id { get; set; }

        public string Name { get; set; }
    }
}
