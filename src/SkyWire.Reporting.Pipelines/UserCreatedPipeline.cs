using AutoMapper;
using SkyWire.Reporting.DataAccess;
using SkyWire.Reporting.Infrastructure;
using SkyWire.Reporting.Models;
using SkyWire.Reporting.Transformations;
using System.Collections.Generic;
using System.Threading.Tasks;

namespace SkyWire.Reporting.Pipelines
{
    public class UserCreatedPipeline : IPipeline
    {
        private readonly IConfigurationRepository _configurationRepository;
        private readonly ITransformationFactory _transformationFactory;
        private readonly IMapper _mapper;

        public UserCreatedPipeline(
            IConfigurationRepository configurationRepository,
            ITransformationFactory transformationFactory,
            IMapper mapper)
        {
            _configurationRepository = configurationRepository;
            _transformationFactory = transformationFactory;
            _mapper = mapper;
        }

        public virtual string Action => Actions.USER_CREATED;

        public async Task ExecuteAsync(IEnumerable<AuditEvent> auditEvents)
        {
            var reportUsers = await _transformationFactory.CreateTranformationAsync<ConfigurationUser>(auditEvents);

            var users = _mapper.Map<User[]>(reportUsers);

            await _configurationRepository.AddAllUsers(users);
        }
    }
}
