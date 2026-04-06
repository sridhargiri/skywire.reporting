using System;

namespace SkyWire.Reporting.Pipelines.Pos.Models
{
    public class TimePunchEvent
    {
        public DateTime ClockedIn { get; set; }
        public Guid ClockedInTerminalId { get; set; }
        public Guid UserId { get; set; }
        public virtual User User { get; set; }
        public Guid ProfitCenterId { get; set; }
        public virtual Enterprise Enterprise { get; set; }
        public virtual Property Property { get; set; }
        public virtual ProfitCenter ProfitCenter { get; set; }
        public Guid ShiftId { get; set; }
        public string RoleName { get; set; }
        public Guid Id { get; set; }
        public bool IsDeleted { get; set; }
        public string Name { get; set; }
        public Terminal Terminal { get; set; }

        public DateTime UtcClockedIn { get; set; }
    }
}
