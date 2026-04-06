using SkyWire.Providers.Core.Events;
using SkyWire.Providers.Core.Organization;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace SkyWire.Reporting.Pipelines.Pos.Models
{
    public class TipEvent
    {
        /// <summary>
        /// Gets or sets the user that accepts the tip
        /// </summary>
        public User AffectedUser { get; set; }

        /// <summary>
        /// Gets or sets the tip amount.
        /// </summary>
        public decimal Amount { get; set; }

        /// <summary>
        /// Gets or sets the application identifier the order was created on.
        /// </summary>
        public string ApplicationId { get; set; }

        /// <summary>
        /// Gets or sets the application name the order was created on.
        /// </summary>
        public string ApplicationName { get; set; }

        /// <summary>
        /// Gets or sets the user that authorized the tip.
        /// </summary>
        public User AuthorizedByUser { get; set; }

        /// <summary>
        /// Gets or sets the business date.
        /// Note: In later versions this has been replaced with BusinessStartTime for timezone reasons.
        /// </summary>
        [Obsolete("Legacy only. Should be calculated dynamically using BusinessStartTime due to timezones adjusting the time day of day and changing the date.")]
        public DateTime? BusinessDate { get; set; }

        /// <summary>
        /// Gets or sets the time of day when the business day begins.
        /// </summary>
        public DateTime BusinessStartTime { get; set; }

        /// <summary>
        /// Gets or sets the day the tip was created on
        /// </summary>
        public DateTime CreatedDateTime { get; set; }

        /// <summary>
        /// Gets or sets the identifier for the tip.
        /// </summary>
        public Guid Id { get; set; }

        /// <summary>
        /// Gets or sets the local date the tip was created on.
        /// </summary>
        public DateTime LocalCreatedDateTime { get; set; }

        /// <summary>
        /// Gets or sets the string identifier the tip is associated with.
        /// </summary>
        public string Name { get; set; }

        /// <summary>
        /// Gets or sets the user that collected the tip.
        /// </summary>
        public User OwnerUser { get; set; }

        /// <summary>
        /// Gets or sets the RevenueCenter the tip occurred on.
        /// </summary>
        public RevenueCenter RevenueCenter { get; set; }

        /// <summary>
        /// Gets or sets the Terminal the tip occurred on.
        /// </summary>
        public Providers.Core.Devices.Terminal Terminal { get; set; }

        /// <summary>
        /// Gets or sets pending status of the tip.
        /// </summary>
        public TipStatus TipStatus { get; set; }

        /// <summary>
        /// Gets or sets the tip type.
        /// </summary>
        public TipType TipType { get; set; }
    }
}
