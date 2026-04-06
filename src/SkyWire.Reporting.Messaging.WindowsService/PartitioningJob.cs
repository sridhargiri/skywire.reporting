using Autofac;
using log4net;
using Quartz;
using SkyWire.Reporting.DataAccess;
using System;
using System.Data.Entity;
using System.Threading.Tasks;

namespace SkyWire.Reporting.Messaging.WindowsService
{
    public class PartitioningJob : IJob
    {
        private static readonly ILog Log = LogManager.GetLogger(System.Reflection.MethodBase.GetCurrentMethod().DeclaringType);

        private readonly IMessageListener _messageListener;

        public PartitioningJob()
            : this (AutofacContainer.Instance.Resolve<IMessageListener>())
        {
        }

        public PartitioningJob(IMessageListener messageListener)
        {
            _messageListener = messageListener;
        }

        public async Task Execute(IJobExecutionContext context)
        {
            try
            {
                Log.Info("Partitioning Job started.");

                // Turn off queue processing while database work is happening.
                await _messageListener.PauseAsync();

                using (var reportingContext = new ReportingContext())
                {
                    // Allow connection to remain open for 6 hours to partition reports.
                    reportingContext.Database.CommandTimeout = (int)TimeSpan.FromHours(6).TotalSeconds;

                    // Partition reporting.
                    await reportingContext.Database.ExecuteSqlCommandAsync(TransactionalBehavior.DoNotEnsureTransaction, "exec [dbo].[PartitionReporting]");
                }
            }
            catch (Exception exception)
            {
                Log.Error(exception);
            }
            finally
            {
                Log.Info("Partitioning Job complete.");
                // Turn queue processing back on when job is complete.
                await _messageListener.ResumeAsync();
            }
        }
    }
}
