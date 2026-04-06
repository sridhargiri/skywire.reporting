using Autofac;
using log4net;
using Quartz;
using Quartz.Impl;
using SkyWire.Reporting.Common;
using SkyWire.Reporting.DataAccess;
using SkyWire.Reporting.Infrastructure;
using SkyWire.Reporting.Messaging.RabbitMq;
using System;
using System.ServiceProcess;
using System.Threading.Tasks;

namespace SkyWire.Reporting.Messaging.WindowsService
{
    partial class ReportingService : ServiceBase
    {
        private static readonly ILog Log = LogManager.GetLogger(System.Reflection.MethodBase.GetCurrentMethod().DeclaringType);

        private readonly IMessageListener _messageListener;

        private IScheduler _scheduler;

        public ReportingService()
        {
            this.InitializeComponent();

            _messageListener = AutofacContainer.Instance.Resolve<IMessageListener>();
        }

        public void StartDebug() => this.OnStart(null);

        protected override async void OnStart(string[] args)
        {
            try
            {
                _scheduler = await new StdSchedulerFactory().GetScheduler();
                await _scheduler.Start();

                await _messageListener.StartAsync();

                var job = JobBuilder
                    .Create<PartitioningJob>()
                    .Build();

                var trigger = TriggerBuilder
                    .Create()
                    .WithCronSchedule("0 0 2 1/1 * ? *")
                    .Build();

                await _scheduler.ScheduleJob(job, trigger);
            }
            catch(Exception exception)
            {
                Log.Fatal(exception);
            }
        }

        protected override async void OnStop()
        {
            await _messageListener.StopAsync();

            if (_scheduler != null)
                await _scheduler.Shutdown();
        }
    }
}
