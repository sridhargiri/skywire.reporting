using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace SkyWire.Reporting.Pipelines.Pos.Models
{
    public class TransactionResponse
    {
        public Guid Id { get; set; }
        public Guid TransactionId { get; set; }
        public string AccountNumber { get; set; }
        public decimal Amount { get; set; }
        public decimal Tip { get; set; }
        public string Invoice { get; set; }
        public string ApiTransactionId { get; set; }
        public string Message { get; set; }
        public string StatusCode { get; set; }
        public string ReferenceId { get; set; }
        public string CustomerReceiptText { get; set; }
        public string MerchantReceiptText { get; set; }
        public DateTime CreatedDate { get; set; }
        public string CustomerReference { get; set; }
        public decimal Tax { get; set; }

        public virtual Transaction Transaction { get; set; }
        public string Notes { get; set; }

        public DateTime UtcCreatedDate { get; set; }

        public string CardType { get; set; }
    }
}
