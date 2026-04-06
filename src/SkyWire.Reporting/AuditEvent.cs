using System;

namespace SkyWire.Reporting
{
    public class AuditEvent
    {
        public string Action { get; set; }

        public string ApplicationName { get; set; }

        public string AuthorizedByUserName { get; set; }

        public string AuthorizedByFirstName { get; set; }

        public string AuthorizedByLastName { get; set; }

        public string AuthorizedByObjectId { get; set; }

        public DateTime BusinessDate { get; set; }

        public DateTime CreatedDateTime { get; set; }

        public string Data { get; set; }

        public string FirstName { get; set; }

        public string Key { get; set; }

        public string LastName { get; set; }

        public DateTime LocalCreatedDateTime { get; set; }

        public string Metadata { get; set; }

        public string UserName { get; set; }

        public string UserObjectId { get; set; }

        public string Version { get; set; }
    }
}
