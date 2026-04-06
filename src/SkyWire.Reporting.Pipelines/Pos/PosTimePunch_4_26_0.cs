using AutoMapper;
using SkyWire.Reporting.Common;
using SkyWire.Reporting.Pipelines.Pos.Models;
using SkyWire.Reporting.Transformations;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace SkyWire.Reporting.Pipelines.Pos
{
    public class PosTimePunch_4_26_0 : Transformation<StagedTimePunch>
    {
        private readonly IMapper _mapper;

        public PosTimePunch_4_26_0(IMapper mapper)
        {
            _mapper = mapper;
        }

        public override string ApplicationName => PosConstants.APPLICATION_NAME;

        public override string Version => "4.26.0";

        public override Task<IEnumerable<StagedTimePunch>> TransformAsync(IEnumerable<AuditEvent> auditEvents) =>
            Task.FromResult(_mapper.Map<IEnumerable<StagedTimePunch>>(auditEvents.Select(e => e.Data.FromJson<TimePunchEvent>())));
    }
}
