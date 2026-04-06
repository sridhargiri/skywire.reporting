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
    public class ClosedOrderPipeline : IPipeline
    {
        private readonly IConfigurationRepository _configurationRepository;
        private readonly IReportRepository<Order> _orderRepository;
        private readonly IMapper _mapper;
        private readonly ITransformationFactory _transformationFactory;

        public ClosedOrderPipeline(
            IConfigurationRepository configurationRepository,
            IReportRepository<Order> orderRepository,
            IMapper mapper,
            ITransformationFactory transformationFactory)
        {
            _configurationRepository = configurationRepository;
            _orderRepository = orderRepository;
            _mapper = mapper;
            _transformationFactory = transformationFactory;
        }

        public string Action => Actions.CLOSED_ORDER;

        public async Task ExecuteAsync(IEnumerable<AuditEvent> auditEvents)
        {
            var reportOrders = await _transformationFactory.CreateTranformationAsync<ReportOrder>(auditEvents);

            var revenueCenters = _mapper.Map<RevenueCenter[]>(reportOrders);
            var terminals = _mapper.Map<Terminal[]>(reportOrders);
            var orders = _mapper.Map<Order[]>(reportOrders);

            await _configurationRepository.AddRevenueCenters(revenueCenters);
            await _configurationRepository.AddTerminalsAsync(terminals);
            await _orderRepository.AddAllAsync(orders);
        }
    }
}
