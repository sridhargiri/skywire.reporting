using AutoMapper;
using SkyWire.Reporting.DataAccess;
using SkyWire.Reporting.Infrastructure;
using SkyWire.Reporting.Models;
using SkyWire.Reporting.Transformations;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace SkyWire.Reporting.Pipelines
{
    public abstract class TipPipeline : IPipeline
    {
        private readonly IConfigurationRepository _configurationRepository;
        private readonly IReportTipRepository _tipRepository;
        private readonly IMapper _mapper;
        private readonly ITransformationFactory _transformationFactory;

        public TipPipeline(
            IConfigurationRepository configurationRepository,
            IReportTipRepository tipRepository,
            IMapper mapper,
            ITransformationFactory transformationFactory)
        {
            _configurationRepository = configurationRepository;
            _tipRepository = tipRepository;
            _mapper = mapper;
            _transformationFactory = transformationFactory;
        }

        public abstract string Action { get; }

        public async Task ExecuteAsync(IEnumerable<AuditEvent> auditEvents)
        {
            var reportTips = await _transformationFactory.CreateTranformationAsync<ReportTip>(auditEvents);

            var revenueCenters = _mapper.Map<RevenueCenter[]>(reportTips);
            var terminals = _mapper.Map<Terminal[]>(reportTips);

            await _configurationRepository.AddRevenueCenters(revenueCenters);
            await _configurationRepository.AddTerminalsAsync(terminals);

            var filteredTips = new List<Tip>();
            var canceledTips = new List<Tip>();

            _mapper.Map<Tip[]>(reportTips)
                .ToList()
                .ForEach(t =>
                {
                    if (t.TipStatus == ReportTipStatus.Canceled.ToString())
                        canceledTips.Add(t);
                    else
                        filteredTips.Add(t);
                });
            
            await _tipRepository.AddAllAsync(filteredTips);
            await _tipRepository.DeleteAllAsync(canceledTips);
        }
    }
}
