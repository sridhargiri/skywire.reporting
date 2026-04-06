using System.Collections.Generic;
using System.Linq;
using System.Management.Automation;
using System.Threading;
using System.Threading.Tasks;

namespace SkyWire.Reporting.Common
{
    public class ScriptService : IScriptService
    {
        public async Task<IEnumerable<string>> RunPowerShellAsync(string script, CancellationTokenSource cancellationTokenSource)
        {
            using (var powerShell = PowerShell.Create())
            {
                powerShell.AddScript(script);

                var task = powerShell.BeginInvoke();

                while (!task.IsCompleted &&
                       !cancellationTokenSource.IsCancellationRequested)
                    await Task.Delay(1000);

                return powerShell
                    .EndInvoke(task)
                    .Select(o => o?.ToString())
                    .Where(s => !string.IsNullOrEmpty(s));
            }
        }
    }
}
