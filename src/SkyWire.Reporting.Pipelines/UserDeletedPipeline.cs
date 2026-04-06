using AutoMapper;
using SkyWire.Reporting.DataAccess;
using SkyWire.Reporting.Infrastructure;
using SkyWire.Reporting.Models;
using SkyWire.Reporting.Transformations;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Threading.Tasks;

namespace SkyWire.Reporting.Pipelines
{
    public class UserDeletedPipeline : IPipeline
    {
        private readonly IConfigurationRepository _configurationRepository;
        private readonly ITransformationFactory _transformationFactory;
        private readonly IMapper _mapper;

        public UserDeletedPipeline(
            IConfigurationRepository configurationRepository,
            ITransformationFactory transformationFactory,
            IMapper mapper)
        {
            _configurationRepository = configurationRepository;
            _transformationFactory = transformationFactory;
            _mapper = mapper;
        }

        public virtual string Action => Actions.USER_DELETED;

        public async Task ExecuteAsync(IEnumerable<AuditEvent> auditEvents)
        {
            var reportUsers = await _transformationFactory.CreateTranformationAsync<ConfigurationUser>(auditEvents);

            var users = _mapper.Map<User[]>(reportUsers);

            users
                .ToList()
                .ForEach(u => u.IsTerminated = true);

            await _configurationRepository.AddAllUsers(users);
        }
    }
}
