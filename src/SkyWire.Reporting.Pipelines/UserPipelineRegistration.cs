using Autofac;
using SkyWire.Reporting.Infrastructure;
using SkyWire.Reporting.Pipelines.Pos;
using SkyWire.Reporting.Transformations;

namespace SkyWire.Reporting.Pipelines
{
    internal static class UserPipelineRegistration
    {
        public static ContainerBuilder AddUsers(this ContainerBuilder containerBuilder)
        {
            containerBuilder
                .RegisterType<UserCreatedPipeline>()
                .As<IPipeline>();

            containerBuilder
                .RegisterType<UserUpdatedPipeline>()
                .As<IPipeline>();

            containerBuilder
                .RegisterType<UserDeletedPipeline>()
                .As<IPipeline>();

            containerBuilder
                .RegisterType<PosConfigurationUser_4_26_0>()
                .As<ITransformation>();

            return containerBuilder;
        }
    }
}
