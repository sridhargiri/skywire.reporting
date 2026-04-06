using System;
using System.IO;
using System.ServiceProcess;
using System.Threading;

namespace SkyWire.Reporting.Messaging.WindowsService
{
    static class Program
    {
        /// <summary>
        /// The main entry point for the application.
        /// </summary>
        static void Main()
        {
            Directory.SetCurrentDirectory(AppDomain.CurrentDomain.BaseDirectory);
            log4net.Config.XmlConfigurator.ConfigureAndWatch(new FileInfo("log4net.config"));

#if !DEBUG
            ServiceBase.Run(
                new ServiceBase[]
                {
                    new ReportingService(),
                });
#else
            var reportingService = new ReportingService();
            reportingService.StartDebug();

            Thread.Sleep(Timeout.Infinite);
#endif
        }
    }
}
