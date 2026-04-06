using System.Configuration;
using System.Net;
using System.Net.Mail;

namespace SkyWire.Reporting.Common
{
    public class EmailService : IEmailService
    {
        public void SendMail(string emailBody)
        {
            ServicePointManager.SecurityProtocol = SecurityProtocolType.Tls12;
            using (SmtpClient smtp = new SmtpClient())
            {
                using (MailMessage message = new MailMessage())
                {

                    string emailFrom = ConfigurationManager.AppSettings["SendingEmailAddress"];
                    string emailSubject = ConfigurationManager.AppSettings["SendingEmailSubject"];
                    string[] emailToAddresses = ConfigurationManager.AppSettings["RecievingEmails"].Split(';');
                    string password = ConfigurationManager.AppSettings["SendingEmailPassword"];

                    message.From = new MailAddress(emailFrom);
                    for (int i = 0; i < emailToAddresses.Length; i++)
                    {
                        message.To.Add(new MailAddress(emailToAddresses[i]));
                    }
                    message.Subject = emailSubject;
                    message.IsBodyHtml = true;
                    message.Body = emailBody;

                    smtp.Port = int.Parse(ConfigurationManager.AppSettings["SendingEmailPort"]);
                    smtp.Host = ConfigurationManager.AppSettings["SendingEmailHost"];
                    smtp.EnableSsl = bool.Parse(ConfigurationManager.AppSettings["SendingEmailEnableSSL"]);
                    smtp.UseDefaultCredentials = false;
                    smtp.Credentials = new NetworkCredential(emailFrom, password);
                    smtp.DeliveryMethod = SmtpDeliveryMethod.Network;
                    smtp.Send(message);
                }
            }
        }
    }
}
