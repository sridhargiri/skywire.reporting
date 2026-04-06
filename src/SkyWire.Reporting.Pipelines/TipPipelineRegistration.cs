using Autofac;
using SkyWire.Reporting.Infrastructure;
using SkyWire.Reporting.Pipelines.Pos;
using SkyWire.Reporting.Transformations;

namespace SkyWire.Reporting.Pipelines
{
    internal static class TipPipelineRegistration
    {
        public static ContainerBuilder AddTips(this ContainerBuilder containerBuilder)
        {
            containerBuilder
                .RegisterType<PosReportTips_4_26_0>()
                .As<ITransformation>();

            containerBuilder
                .RegisterType<TipTransferPipeline>()
                .As<IPipeline>();

            containerBuilder
                .RegisterType<TipAcceptPipeLine>()
                .As<IPipeline>();

            containerBuilder
                .RegisterType<TipCancelPipeline>()
                .As<IPipeline>();

            containerBuilder
                .RegisterType<TipClockoutPipeLine>()
                .As<IPipeline>();

            containerBuilder
                .RegisterType<TipPayoutPipeline>()
                .As<IPipeline>();

            return containerBuilder;
        }
    }
}
