using AutoMapper;
using SkyWire.Reporting.DataAccess;
using SkyWire.Reporting.Infrastructure;
using SkyWire.Reporting.Models;
using SkyWire.Reporting.Transformations;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace SkyWire.Reporting.Pipelines
{
    public class ClockedInPipeline : IPipeline
    {
        private readonly IStagedRepository _stagedRepository;
        private readonly ITransformationFactory _transformationFactory;
        private readonly IMapper _mapper;

        public ClockedInPipeline(
            IStagedRepository stagedRepository,
            ITransformationFactory transformationFactory,
            IMapper mapper)
        {
            _stagedRepository = stagedRepository;
            _transformationFactory = transformationFactory;
            _mapper = mapper;
        }

        public virtual string Action => Actions.CLOCKED_IN;

        public async Task ExecuteAsync(IEnumerable<AuditEvent> auditEvents)
        {
            var stagedTimePunches = await _transformationFactory.CreateTranformationAsync<StagedTimePunch>(auditEvents);
            var timePunches = _mapper.Map<IEnumerable<TimePunch>>(stagedTimePunches);

            await _stagedRepository.AddAllTimePunchesAsync(timePunches);
        }
    }
}
