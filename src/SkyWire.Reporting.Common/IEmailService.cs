using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace SkyWire.Reporting.Common
{
    public interface IEmailService
    {
        void SendMail(string messageBody);
    }
}
