using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Linq;

namespace SkyWire.Reporting.Pipelines.Pos.Models
{
    public class Transaction
    {
        public Transaction()
        {
            this.CardData = new List<PrintableCardData>();
            this.TransactionResponses = new List<TransactionResponse>();
        }

        public decimal? Authorized { get; set; }
        public virtual ICollection<PrintableCardData> CardData { get; set; }
        public decimal Change { get; set; }
        public Guid CreatedByUserId { get; set; }
        public string CrossReference { get; set; }
        public string ExtendedData { get; set; }
        public decimal Gratuity { get; set; } 
        public Guid? HouseAccountGroupId { get; set; }
        public virtual HouseAccountGroup HouseAccountGroup { get; set; }
        public string HumanReadableTranId { get; set; }
        public Guid Id { get; set; }
        public bool IsDeleted { get; set; }
        public DateTime LastModifiedDateStamp { get; set; }
        public Guid OwnerId { get; set; }
        public int OwningCheckNumber { get; set; }
        public decimal Requested { get; set; }
        public decimal Tax { get; set; }
        public string TenderMemo { get; set; }
        public virtual TenderType TenderType { get; set; }
        public Guid? TenderType_Id { get; set; }
        public TransType TypeOfTransaction { get; set; }
        public Guid UserId { get; set; }
        public bool WasVoided { get; set; }
        public ICollection<TransactionResponse> TransactionResponses { get; set; }

        public DateTime UtcOpenDateStamp { get; set; }

        public DateTime? UtcTimeoutDate { get; set; }

        public DateTime UtcLastModifiedDateStamp { get; set; }
    }
}
