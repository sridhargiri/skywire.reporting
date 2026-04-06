using Autofac;
using SkyWire.Reporting.Infrastructure;
using SkyWire.Reporting.Pipelines.Pos;
using SkyWire.Reporting.Transformations;

namespace SkyWire.Reporting.Pipelines
{
    public static class NoSalePipelineRegistration
    {
        public static ContainerBuilder AddNoSales(this ContainerBuilder containerBuilder)
        {
            containerBuilder
                .RegisterType<PosNoSale_4_27_0>()
                .As<ITransformation>();

            containerBuilder
                .RegisterType<PosNoSale_4_29_0>()
                .As<ITransformation>();

            containerBuilder
                .RegisterType<NoSalePipeline>()
                .As<IPipeline>();

            containerBuilder
                .RegisterType<DrawerClaimedPipeline>()
                .As<IPipeline>();

            containerBuilder
                .RegisterType<DrawerReleasedPipeline>()
                .As<IPipeline>();

            containerBuilder
                .RegisterType<PayOutPipeline>()
                .As<IPipeline>();

            containerBuilder
                .RegisterType<PayInPipeline>()
                .As<IPipeline>();

            return containerBuilder;
        }
    }
}
