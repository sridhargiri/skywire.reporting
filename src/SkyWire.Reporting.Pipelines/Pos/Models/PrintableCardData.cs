using System;

namespace SkyWire.Reporting.Pipelines.Pos.Models
{
    public class PrintableCardData
    {
        public Guid Id { get; set; }
        [Obsolete]
        public string CardBrand { get; set; }
        [Obsolete]
        public string CardNumber { get; set; }
        public string Authorization { get; set; }
        public string Expiration { get; set; }
        public string RefNo { get; set; }
        public string InvoiceNo { get; set; }
        public string Authorized { get; set; }
        public string Balance { get; set; }
    }
}