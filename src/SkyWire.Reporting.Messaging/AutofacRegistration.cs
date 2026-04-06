using Autofac;

namespace SkyWire.Reporting.Messaging
{
    public static class AutofacRegistration
    {
        public static ContainerBuilder AddMessaging(this ContainerBuilder containerBuilder)
        {
            containerBuilder
                .RegisterType<QueueStrategyFactory>()
                .As<IQueueStrategyFactory>();

            return containerBuilder;
        }
    }
}
