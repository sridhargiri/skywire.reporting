using Autofac;

namespace SkyWire.Reporting.Messaging.RabbitMq
{
    public static class AutofacRegistration
    {
        public static ContainerBuilder AddMessagingRabbitMq(this ContainerBuilder containerBuilder)
        {
            containerBuilder
                .RegisterType<RabbitMqMessageListener>()
                .As<IMessageListener>()
                .SingleInstance();

            containerBuilder
                .RegisterType<RabbitMqMessageQueue>()
                .As<IMessageQueue>();

            containerBuilder
                .RegisterType<RabbitMqAuditEventQueueStrategy>()
                .As<IQueueStrategy>();

            return containerBuilder;
        }
    }
}
