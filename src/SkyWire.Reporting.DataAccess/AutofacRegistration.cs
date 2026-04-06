using Autofac;
using SkyWire.Reporting.Models;

namespace SkyWire.Reporting.DataAccess
{
    public static class AutofacRegistration
    {
        public static ContainerBuilder AddDataAccess(this ContainerBuilder containerBuilder)
        {
            containerBuilder
                .RegisterType<ConfigurationRepository>()
                .As<IConfigurationRepository>();

            containerBuilder
                .RegisterType<EventRepository>()
                .As<IEventRepository>();

            containerBuilder
                .RegisterType<ReportOrderRepository>()
                .As<IReportRepository<Order>>();

            containerBuilder
                .RegisterType<ReportOrderRepository>()
                .As<IReportOrderRepository>();

            containerBuilder
                .RegisterType<ReportTipRepository>()
                .As<IReportTipRepository>();

            containerBuilder
                .RegisterType<StagedRepository>()
                .As<IStagedRepository>();

            containerBuilder
                .RegisterType<NoSaleRepository>()
                .As<IReportRepository<NoSale>>();

            return containerBuilder;
        }
    }
}
