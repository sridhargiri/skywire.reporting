using Autofac;

namespace SkyWire.Reporting.Transformations
{
    public static class AutofacRegistration
    {
        public static ContainerBuilder AddTransformations(this ContainerBuilder containerBuilder)
        {
            containerBuilder
                .RegisterType<TransformationFactory>()
                .As<ITransformationFactory>();

            return containerBuilder;
        }
    }
}
