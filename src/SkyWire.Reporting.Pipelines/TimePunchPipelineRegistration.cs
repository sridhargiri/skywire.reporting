using Autofac;
using SkyWire.Reporting.Infrastructure;
using SkyWire.Reporting.Pipelines.Pos;
using SkyWire.Reporting.Transformations;

namespace SkyWire.Reporting.Pipelines
{
    public static class TimePunchPipelineRegistration
    {
        public static ContainerBuilder AddTimePunches(this ContainerBuilder containerBuilder)
        {
            containerBuilder
                .RegisterType<ClockedInPipeline>()
                .As<IPipeline>();

            containerBuilder
                .RegisterType<ClockedOutPipeline>()
                .As<IPipeline>();

            containerBuilder
                .RegisterType<PosTimePunch_4_26_0>()
                .As<ITransformation>();

            return containerBuilder;
        }
    }
}
