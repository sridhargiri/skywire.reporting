using Autofac;

namespace SkyWire.Reporting.Infrastructure
{
    public static class AutofacRegistration
    {
        public static ContainerBuilder AddInfrastructure(this ContainerBuilder containerBuilder)
        {
            containerBuilder
                .RegisterType<EventService>()
                .As<IEventService>();

            containerBuilder
                .RegisterType<PipelineService>()
                .As<IPipelineService>();

            return containerBuilder;
        }
    }
}
