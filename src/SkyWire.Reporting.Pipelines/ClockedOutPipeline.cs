using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;
using SkyWire.Reporting.DataAccess;
using SkyWire.Reporting.Infrastructure;
using SkyWire.Reporting.Transformations;

namespace SkyWire.Reporting.Pipelines
{
    public class ClockedOutPipeline : IPipeline
    {
        private IStagedRepository _stagedRepository;
        private ITransformationFactory _transformationFactory;

        public ClockedOutPipeline(
            IStagedRepository stagedRepository,
            ITransformationFactory transformationFactory)
        {
            _stagedRepository = stagedRepository;
            _transformationFactory = transformationFactory;
        }

        public string Action => Actions.CLOCKED_OUT;

        public async Task ExecuteAsync(IEnumerable<AuditEvent> auditEvents)
        {
            var stagedTimePunchIds = (await _transformationFactory
                .CreateTranformationAsync<StagedTimePunch>(auditEvents))
                .Select(t => t.Id);

            await _stagedRepository.RemoveAllTimePunchesAsync(stagedTimePunchIds);
        }
    }
}
