using Autofac;
using AutoMapper;
using SkyWire.Reporting.Common;
using SkyWire.Reporting.DataAccess;
using SkyWire.Reporting.Infrastructure;
using SkyWire.Reporting.Messaging.RabbitMq;
using SkyWire.Reporting.Pipelines;
using SkyWire.Reporting.Pipelines.Pos.Mappings;
using SkyWire.Reporting.Transformations;

namespace SkyWire.Reporting.Messaging.WindowsService
{
    public static class AutofacRegistration
    {
        public static ContainerBuilder AddMessagingWindowsService(this ContainerBuilder containerBuilder)
        {
            Mapper.Initialize(c =>
            {
                c.AddProfile<ReportProfile>();
                c.AddProfile<TimePunchProfile>();
            });

            containerBuilder
                .AddCommon()
                .AddDataAccess()
                .AddInfrastructure()
                .AddMessaging()
                .AddMessagingRabbitMq()
                .AddPipelines()
                .AddTransformations();

            containerBuilder.RegisterInstance(Mapper.Instance);

            return containerBuilder;
        }
    }
}
