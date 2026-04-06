using Autofac;
using System;

namespace SkyWire.Reporting.Messaging.WindowsService
{
    public static class AutofacContainer
    {
        private static readonly Lazy<IContainer> Container = new Lazy<IContainer>(() =>
            new ContainerBuilder()
                .AddMessagingWindowsService()
                .Build());

        public static IContainer Instance => Container.Value;
    }
}
