using System;
using System.Collections.Generic;

namespace SkyWire.Reporting
{
    public class ReportPayment
    {   
        public ReportPayment() 
        { 
            PaymentResponses= new HashSet<ReportPaymentResponse>();
        }
        public ConfigurationApplication Application { get; set; }
        public string Id { get; set; }
        public decimal Amount { get; set; }
        public ConfigurationUser AuthorizedBy { get; set; }
        public decimal Tip { get; set; }
        public decimal PromptedAmount { get; set; }
        public decimal Tax { get; set; }
        public string TenderArbDisplayName { get; set; }
        public string TenderConfigurationName { get; set; }
        public string TenderCategory { get; set; }
        public string InterfaceName { get; set; }
        public ReportPaymentType PaymentType { get; set; }
        public ReportPaymentStatus PaymentStatus { get; set; }
        public string Reference { get; set; }
        public ConfigurationTerminal Terminal { get; set; }
        public ConfigurationRevenueCenter RevenueCenter { get; set; }
        public ConfigurationUser AmountOwner { get; set; }
        public ConfigurationUser TipOwner { get; set; }
        public ConfigurationUser User { get; set; }
        public ReportAccount Account { get; set; }
        public ReportDateTime DateTime { get; set; }
        public string Notes { get; set; }
        public string CardNumber { get; set; }
        public string Details { get; set; }
        public ICollection<ReportPaymentResponse> PaymentResponses { get; set; }
    }
}
