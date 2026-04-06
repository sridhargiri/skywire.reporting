using AutoMapper;
using SkyWire.Reporting.DataAccess;
using SkyWire.Reporting.Transformations;

namespace SkyWire.Reporting.Pipelines
{
    public class UserUpdatedPipeline : UserCreatedPipeline
    {
        public UserUpdatedPipeline(
            IConfigurationRepository configurationRepository,
            ITransformationFactory transformationFactory,
            IMapper mapper)
            : base(configurationRepository, transformationFactory, mapper)
        {
        }

        public override string Action => Actions.USER_UPDATED;
    }
}
