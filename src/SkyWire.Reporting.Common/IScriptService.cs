using System.Collections.Generic;
using System.Threading;
using System.Threading.Tasks;

namespace SkyWire.Reporting.Common
{
    /// <summary>
    /// Represents a service to execute various types of operating system scripts.
    /// </summary>
    public interface IScriptService
    {
        /// <summary>
        /// Executes the given script in powershell.
        /// </summary>
        /// <param name="script">The script to execute.</param>
        /// <param name="cancellationTokenSource">The ability to cancel waiting for a script to execute.</param>
        /// <returns>The output values from the script.</returns>
        Task<IEnumerable<string>> RunPowerShellAsync(string script, CancellationTokenSource cancellationTokenSource);
    }
}
