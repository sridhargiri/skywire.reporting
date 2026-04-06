using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace SkyWire.Reporting.Pipelines.Pos.Models
{
    public class MergeOrderEvent : OrderEvent
    {
        public Guid RemovedOrderId { get; set; }
    }
}
