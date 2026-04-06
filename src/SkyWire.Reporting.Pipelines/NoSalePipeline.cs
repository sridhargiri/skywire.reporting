using AutoMapper;
using SkyWire.Reporting.DataAccess;
using SkyWire.Reporting.Infrastructure;
using SkyWire.Reporting.Models;
using SkyWire.Reporting.Transformations;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace SkyWire.Reporting.Pipelines
{
    public class NoSalePipeline : IPipeline
    {
        private readonly IMapper _mapper;
        private readonly ITransformationFactory _transformationFactory;
        private readonly IReportRepository<NoSale> _reportRepository;

        public NoSalePipeline(
            IMapper mapper,
            ITransformationFactory transformationFactory,
            IReportRepository<NoSale> reportRepository)
        {
            _mapper = mapper;
            _transformationFactory = transformationFactory;
            _reportRepository = reportRepository;
        }

        public virtual string Action => Actions.NO_SALE;

        public async Task ExecuteAsync(IEnumerable<AuditEvent> auditEvents)
        {
            var reportNoSales = await _transformationFactory.CreateTranformationAsync<ReportNoSale>(auditEvents);
            var noSales = _mapper.Map<IEnumerable<NoSale>>(reportNoSales);

            await _reportRepository.AddAllAsync(noSales);
        }
    }
}
