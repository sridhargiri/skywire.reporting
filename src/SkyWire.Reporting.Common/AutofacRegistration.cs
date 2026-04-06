using Autofac;

namespace SkyWire.Reporting.Common
{
    public static class AutofacRegistration
    {
        public static ContainerBuilder AddCommon(this ContainerBuilder containerBuilder)
        {
            containerBuilder
                .RegisterType<ScriptService>()
                .As<IScriptService>();

            containerBuilder
                .RegisterType<EmailService>()
                .As<IEmailService>();

            return containerBuilder;
        }
    }
}
