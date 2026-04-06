using AutoMapper;
using SkyWire.Reporting.DataAccess;
using SkyWire.Reporting.Models;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace SkyWire.Reporting.Infrastructure
{
    public class EventService : IEventService
    {
        private readonly IEventRepository _eventRepository;
        private readonly IMapper _mapper;

        public EventService(
            IEventRepository eventRepository, 
            IMapper mapper)
        {
            _eventRepository = eventRepository;
            _mapper = mapper;
        }

        public async Task AddAllAsync(IEnumerable<AuditEvent> auditEvents)
        {
            var events = _mapper.Map<Event[]>(auditEvents);

            await _eventRepository.AddAllAsync(events);
        }
    }
}
