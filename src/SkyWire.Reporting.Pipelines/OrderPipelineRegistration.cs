using Autofac;
using SkyWire.Reporting.Infrastructure;
using SkyWire.Reporting.Pipelines.Pos;
using SkyWire.Reporting.Transformations;

namespace SkyWire.Reporting.Pipelines
{
    public static class OrderPipelineRegistration
    {
        public static ContainerBuilder AddClosedOrders(this ContainerBuilder containerBuilder)
        {
            containerBuilder
                .RegisterType<PosReportOrder_4_25_0>()
                .As<ITransformation>();

            containerBuilder
                .RegisterType<PosReportOrder_4_26_0>()
                .As<ITransformation>();

            containerBuilder
                .RegisterType<PosReportOrder_4_26_1>()
                .As<ITransformation>();

            containerBuilder
                .RegisterType<PosReportOrder_4_29_0>()
                .As<ITransformation>();

            containerBuilder
                .RegisterType<PosReportOrder_4_30_0>()
                .As<ITransformation>();
            
            containerBuilder
                .RegisterType<PosReportOrder_4_39_0>()
                .As<ITransformation>();

            containerBuilder
                .RegisterType<PosReportMergeOrder_4_26_0>()
                .As<ITransformation>();

            containerBuilder
                .RegisterType<ClosedOrderPipeline>()
                .As<IPipeline>();

            return containerBuilder;
        }
    }
}
