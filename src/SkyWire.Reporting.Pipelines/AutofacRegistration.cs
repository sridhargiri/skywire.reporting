using Autofac;

namespace SkyWire.Reporting.Pipelines
{
    public static class AutofacRegistration
    {
        public static ContainerBuilder AddPipelines(this ContainerBuilder containerBuilder)
        {
            /**
             * Order of registration of <see cref="IPipeline"/> determines which one 
             * gets processed first.
             */
            containerBuilder
                .AddClosedOrders()
                .AddTips()
                .AddUsers()
                .AddTimePunches()
                .AddNoSales();

            return containerBuilder;
        }
    }
}
