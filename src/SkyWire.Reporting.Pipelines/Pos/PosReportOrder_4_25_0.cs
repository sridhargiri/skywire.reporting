using log4net;
using SkyWire.Providers.Core.Accounts;
using SkyWire.Providers.Core.Payments;
using SkyWire.Reporting.Common;
using SkyWire.Reporting.Models;
using SkyWire.Reporting.Pipelines.Pos.Models;
using SkyWire.Reporting.Transformations;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Runtime.CompilerServices;
using System.Runtime.InteropServices.WindowsRuntime;
using System.Text;
using System.Threading.Tasks;
using Account = SkyWire.Providers.Core.Accounts.Account;
using DiscountType = SkyWire.Reporting.Pipelines.Pos.Models.DiscountType;
using Order = SkyWire.Reporting.Pipelines.Pos.Models.Order;
using PaymentType = SkyWire.Reporting.Pipelines.Pos.Models.PaymentType;
using Sale = SkyWire.Reporting.Pipelines.Pos.Models.Sale;

namespace SkyWire.Reporting.Pipelines.Pos
{
    public class PosReportOrder_4_25_0 : Transformation<ReportOrder>
    {
        private static readonly ILog Log = LogManager.GetLogger(System.Reflection.MethodBase.GetCurrentMethod().DeclaringType);

        // List of BuiltInTenderTypes that have AccountId populated
        private static readonly List<BuiltInTenderType> AccountTenders = new List<BuiltInTenderType>
        {
            BuiltInTenderType.HouseAccount,
            BuiltInTenderType.AtiPoints,
            BuiltInTenderType.CmpPoints,
            BuiltInTenderType.CmplusMember,
            BuiltInTenderType.CmplusPoints,
            BuiltInTenderType.GhsOffer,
            BuiltInTenderType.LmsRoomCharge,
            BuiltInTenderType.MgtLookup,
        };

        private const string DEFAULT_INTERFACE_NAME = "SkyWire";
        private const string DOMESITC_LABEL = "Domestic Currency";
        private const string CASH_LABEL = "Cash";

        public override string ApplicationName => PosConstants.APPLICATION_NAME;

        public override string Version => "4.25.0";

        public override Task<IEnumerable<ReportOrder>> TransformAsync(IEnumerable<AuditEvent> auditEvents) =>
            Task.FromResult(auditEvents
                .Select(a => a.Data.FromJson<OrderEvent>())
                .Select(o => this.TransformReportOrder(o)));

        protected virtual ReportOrder TransformReportOrder(OrderEvent orderEvent)
        {
            try
            {
                var revenueCenter = this.GetConfigurationRevenueCenter(orderEvent);

                var terminal = this.GetConfigurationTerminal(orderEvent);

                var application = new ConfigurationApplication
                {
                    Id = PosConstants.APPLICATION_ID,
                    Name = PosConstants.APPLICATION_NAME,
                };

                var orderAssociation = orderEvent.Order.OrderAssociation;

                var users = orderEvent.Users;
                var order = orderEvent.Order;

                var orderBusinessDate = this.GetOrderBusinessDate(orderEvent);

                return new ReportOrder
                {
                    OriginalOrderNumber = orderEvent.OriginalOrderNumber,
                    Id = orderEvent.Order.Id.ToString(),
                    Application = application,
                    CloseType = 
                        order.CloseType.HasValue ? (ReportCloseType)order.CloseType : 
                        order.IsClosed ? ReportCloseType.Successful :
                        (ReportCloseType?)null,
                    GiftCardsSold = orderEvent.GiftCardsSold?
                        .Select(g => new ReportGiftCardSold
                        {
                            Id = g.Id,
                            GiftCardNumber = g.GiftCardNumber,
                            Name = g.Name,
                            OrderId = order.Id,
                            Amount = g.Amount,
                            IsDeleted = g.IsDeleted,
                            DateTime = new ReportDateTime
                            {
                                BusinessDate = orderBusinessDate,
                                CreatedDateTime = order.CreatedDate.ToUniversalTime(),
                                LocalCreatedDateTime = order.CreatedDate,
                            },
                        })
                        .ToList()
                        ?? Enumerable.Empty<ReportGiftCardSold>(),
                    OrderCustomers = order.CustomerOrders
                        .Select(co => new ReportOrderCustomer
                        {
                            Id = Guid.NewGuid(),
                            Name = co.Customer.Name,
                            IsDeleted = co.IsDeleted,
                            AccountId = co.Customer.AccountNumber,
                            PluginId = co.Customer.PluginId,
                            OrderId = order.Id,
                            DateTime = new ReportDateTime
                            {
                                BusinessDate = orderBusinessDate,
                                CreatedDateTime = co.CreatedDate.ToUniversalTime(),
                                LocalCreatedDateTime = co.CreatedDate,
                            },
                        })
                        .ToList(),
                    Checks = order.Sales
                        .Where(s => !s.IsDeleted &&
                                    !s.IsSeeServer)
                        .GroupBy(s => s.OwningCheckNumber)
                        .Select(s =>
                        {
                            var orderUser = users.First(u => u.Id == order.UserId);
                            return new ReportCheck
                            {
                                TerminalType = orderEvent.TerminalType,
                                Application = application,
                                RevenueCenter = revenueCenter,
                                Terminal = terminal,
                                Id = Guid
                                    .NewGuid()
                                    .ToString(),
                                Accounts = order.CustomerOrders
                                    .Where(co => !co.IsDeleted)
                                    .Select(co =>
                                    {
                                        return new ReportAccount
                                        {
                                            Application = application,
                                            RevenueCenter = revenueCenter,
                                            Terminal = terminal,
                                            Id = co.Id.ToString(),
                                            AccountType = (ReportAccountType)co.Customer.Plugin.PluginType,
                                            DateTime = new ReportDateTime
                                            {
                                                CreatedDateTime = order.ClosedDateStamp.ToUniversalTime(),
                                                BusinessDate = orderBusinessDate,
                                                LocalCreatedDateTime = order.ClosedDateStamp,
                                            },
                                            DisplayName = co.Customer.Name,
                                            Number = co.Customer.AccountNumber,
                                        };
                                    })
                                    .ToList(),
                                AuthorizedBy = new ConfigurationUser
                                {
                                    Id = orderUser.Id.ToString(),
                                    FirstName = orderUser.FirstName,
                                    LastName = orderUser.LastName,
                                    UserName = orderUser.UserName,
                                },
                                BusinessDate = orderBusinessDate,
                                ClosedDateTime = order.ClosedDateStamp.ToUniversalTime(),
                                Daypart = orderEvent.DayParts.FirstOrDefault(dp => dp.CheckNumber == s.Key)?.Name,
                                LocalClosedDateTime = order.ClosedDateStamp,
                                IsRefund = order.IsRefund,
                                RefundReason = orderEvent.RefundReason,
                                Memo = order.Memo,
                                Name = order.TableName,
                                OpenDateTime = order.OpenDateStamp.ToUniversalTime(),
                                LocalOpenDateTime = order.OpenDateStamp,
                                User = new ConfigurationUser
                                {
                                    Id = orderUser.Id.ToString(),
                                    FirstName = orderUser.FirstName,
                                    LastName = orderUser.LastName,
                                    UserName = orderUser.UserName,
                                },
                                Payments = order.Transactions
                                    .Where(t => t.OwningCheckNumber == s.Key &&
                                               !t.IsDeleted &&
                                               !t.TenderType.IsVoid)
                                    .Select(t =>
                                    {
                                        var builtInTenderType = t.TenderType.Tender.BuiltInTenderType;
                                        var account = t.ExtendedData?.FromJson<SkyWire.Providers.Core.Accounts.Account>();
                                        var amountOwner = users.Single(u => u.Id == t.OwnerId);
                                        var tipOwner = users.Single(u => u.Id == t.UserId);
                                        var transactionUser = users.Single(u => u.Id == t.CreatedByUserId);
                                        var houseAccountGroup = t.HouseAccountGroup;

                                        return new ReportPayment
                                        {
                                            Application = application,
                                            // Note: Accounts should always have an account id however we want to safeguard against
                                            // the possibility of a null account id.
                                            Account = account == null ||
                                                      string.IsNullOrEmpty(account.AccountId) ||
                                                     !AccountTenders.Contains(builtInTenderType)
                                                ? null
                                                : new ReportAccount
                                                {
                                                    Application = application,
                                                    RevenueCenter = revenueCenter,
                                                    Terminal = terminal,
                                                    AccountType = builtInTenderType == BuiltInTenderType.HouseAccount
                                                                  ? ReportAccountType.HouseAccount
                                                                  : (ReportAccountType)t.TenderType.Tender.Plugin.PluginType,
                                                    Balance = account.Balance,
                                                    DateTime = new ReportDateTime
                                                    {
                                                        BusinessDate = orderBusinessDate,
                                                        CreatedDateTime = t.LastModifiedDateStamp.ToUniversalTime(),
                                                        LocalCreatedDateTime = t.LastModifiedDateStamp,
                                                    },
                                                    DisplayName = account.DisplayName,
                                                    FirstName = account.FirstName,
                                                    LastName = account.LastName,
                                                    Id = Guid
                                                        .NewGuid()
                                                        .ToString(),
                                                    Number = account.AccountId,
                                                },
                                            Amount = t.Authorized.Value,
                                            AmountOwner = new ConfigurationUser
                                            {
                                                Id = amountOwner.Id.ToString(),
                                                FirstName = amountOwner.FirstName,
                                                LastName = amountOwner.LastName,
                                                UserName = amountOwner.UserName,
                                            },
                                            AuthorizedBy = new ConfigurationUser
                                            {
                                                Id = transactionUser.Id.ToString(),
                                                FirstName = transactionUser.FirstName,
                                                LastName = transactionUser.LastName,
                                                UserName = transactionUser.UserName,
                                            },
                                            Id = t.Id.ToString(),
                                            InterfaceName = t.TenderType.Tender.Plugin?.Name ?? DEFAULT_INTERFACE_NAME,
                                            PaymentStatus = t.WasVoided
                                                ? ReportPaymentStatus.Voided
                                                : ReportPaymentStatus.Charged,
                                            PaymentType = (ReportPaymentType)t.TenderType.Tender.PaymentType,
                                            PromptedAmount = t.Requested,
                                            Reference = t.CrossReference,
                                            RevenueCenter = revenueCenter,
                                            Tax = t.Tax,
                                            TenderCategory = t.TenderType.Tender.DisplayName,
                                            TenderConfigurationName = t.TenderType.ConfigurationName,
                                            Terminal = terminal,
                                            Tip = t.Gratuity,
                                            TipOwner = new ConfigurationUser
                                            {
                                                Id = tipOwner.Id.ToString(),
                                                FirstName = tipOwner.FirstName,
                                                LastName = tipOwner.LastName,
                                                UserName = tipOwner.UserName,
                                            },
                                            User = new ConfigurationUser
                                            {
                                                Id = transactionUser.Id.ToString(),
                                                FirstName = transactionUser.FirstName,
                                                LastName = transactionUser.LastName,
                                                UserName = transactionUser.UserName,
                                            },
                                            DateTime = new ReportDateTime
                                            {
                                                BusinessDate = orderBusinessDate,
                                                CreatedDateTime = t.LastModifiedDateStamp.ToUniversalTime(),
                                                LocalCreatedDateTime = t.LastModifiedDateStamp,
                                            },
                                            TenderArbDisplayName = t.CardData.FirstOrDefault(cd => !string.IsNullOrEmpty(cd.CardBrand))?.CardBrand ??
                                               ((t.TenderType.Name == DOMESITC_LABEL || t.TenderType.Tender.PaymentType == PaymentType.Cash) ? CASH_LABEL :
                                               (builtInTenderType == BuiltInTenderType.HouseAccount && houseAccountGroup != null) ? houseAccountGroup.Name :
                                                t.TenderType.Name),
                                            Notes = new StringBuilder()
                                                .AppendLineWhen($"{account?.DisplayName}", () => !string.IsNullOrEmpty(account?.DisplayName))
                                                .AppendLineWhen($"{account?.CardNumber}", () => !string.IsNullOrEmpty(account?.CardNumber))
                                                .ToString(),
                                            CardNumber = t.CardData.FirstOrDefault(cd => !string.IsNullOrEmpty(cd.CardNumber))?.CardNumber,
                                            Details = this.GetTransactionDetails(t),
                                            PaymentResponses = t.TransactionResponses
                                                .OrderByDescending(tr => tr.CreatedDate)
                                                .Select(tr => new ReportPaymentResponse
                                                {
                                                    Id = Guid.NewGuid(),
                                                    PaymentId = t.Id,
                                                    AccountId = tr.AccountNumber,
                                                    DateTime = new ReportDateTime
                                                    {
                                                        BusinessDate = orderBusinessDate,
                                                        CreatedDateTime = t.LastModifiedDateStamp.ToUniversalTime(),
                                                        LocalCreatedDateTime = t.LastModifiedDateStamp,
                                                    },
                                                    IsDeleted = t.IsDeleted,
                                                })
                                                .ToList(),
                                        };
                                    })
                                    .ToList(),
                                Sales = s
                                    .Select(ss =>
                                    {
                                        var product = orderEvent.Products.SingleOrDefault(p => p.Id == ss.ProductId);
                                        var user = users.Single(u => u.Id == ss.UserId);

                                        return new ReportSale
                                        {
                                            Application = application,
                                            RevenueCenter = revenueCenter,
                                            Id = ss.Id.ToString(),
                                            Amount = ss.MenuPrice,
                                            PriceLevelName = orderEvent.PriceLevels?.FirstOrDefault(pl => pl.Id == ss.PriceLevelId)?.Name,
                                            AuthorizedBy = new ConfigurationUser
                                            {
                                                Id = user.Id.ToString(),
                                                FirstName = user.FirstName,
                                                LastName = user.LastName,
                                                UserName = user.UserName,
                                            },
                                            Cost = product?.Cost ?? 0.00m,
                                            DateTime = new ReportDateTime
                                            {
                                                BusinessDate = orderBusinessDate,
                                                CreatedDateTime = ss.LastOrderedDateTime.ToUniversalTime(),
                                                LocalCreatedDateTime = ss.LastOrderedDateTime,
                                            },
                                            IsNonSalesRevenue = !ss.CountsAsSalesRevenue,
                                            OriginalAmount = ss.OriginalPrice,
                                            ParentSaleIdWhenModifier = ss.ParentSaleWhenModSaleId,
                                            ImmediateParentSaleId = ss.ImmediateParentSaleId ?? ss.ParentSaleWhenModSaleId,
                                            ProductGroupName = product?.GroupName,
                                            ProductName = ss.ProductName,
                                            Quantity = ss.CountOrdered,
                                            SplitGroupId = ss.SplitGroupId,
                                            RevenueTypeName = ss.IsGiftCardSale
                                                ? "Gift Card"
                                                : ss.RevenueTypeName,
                                            SaleStatus =
                                                ss.DiscountClones.Any(dc => !dc.IsDeleted && dc.TypeOfDiscount == DiscountType.Void) ? ReportSaleStatus.Voided :
                                                ss.DiscountClones.Any(dc => !dc.IsDeleted && dc.TypeOfDiscount == DiscountType.Comp) ? ReportSaleStatus.Comped :
                                                ReportSaleStatus.None,
                                            SaleType =
                                                ss.IsGiftCardSale ? ReportSaleType.GiftCard :
                                                ss.IsForcedModifier ? ReportSaleType.ForcedModifier :
                                                ss.IsExceptionModifier ? ReportSaleType.ExceptionModifier :
                                                ReportSaleType.Product,
                                            CustomerDateOfBirth = ss.CustomerDateOfBirth,
                                            Tags = product?.Tags,
                                            Terminal = terminal,
                                            User = new ConfigurationUser
                                            {
                                                Id = user.Id.ToString(),
                                                FirstName = user.FirstName,
                                                LastName = user.LastName,
                                                UserName = user.UserName,
                                            },
                                            Discounts = ss.DiscountClones
                                                .Where(dc => ((dc.TypeOfDiscount == DiscountType.Promo &&
                                                               dc.IsCorrected) ||
                                                               dc.TypeOfDiscount != DiscountType.Promo) &&
                                                              !dc.IsDeleted)
                                                .Select(dc =>
                                                {
                                                    var discount = orderEvent.Discounts.SingleOrDefault(d => d.Id == dc.ParentDiscountId);
                                                    var discountUser = users.Single(u => u.Id == dc.SaleOwnerId);
                                                    var authorizedByUser = users.Single(u => u.Id == dc.AuthorizedById);

                                                    return new ReportDiscount
                                                    {
                                                        Application = application,
                                                        RevenueCenter = revenueCenter,
                                                        Id = dc.Id.ToString(),
                                                        Amount = dc.TypeOfDiscount == DiscountType.Promo
                                                            ? dc.CorrectedAmount
                                                            : ss.MenuPrice,
                                                        AuthorizedBy = new ConfigurationUser
                                                        {
                                                            Id = authorizedByUser.Id.ToString(),
                                                            FirstName = authorizedByUser.FirstName,
                                                            LastName = authorizedByUser.LastName,
                                                            UserName = authorizedByUser.UserName,
                                                        },
                                                        Rate = dc.Rate,
                                                        DateTime = new ReportDateTime
                                                        {
                                                            BusinessDate = orderBusinessDate,
                                                            CreatedDateTime = dc.CreatedDate.ToUniversalTime(),
                                                            LocalCreatedDateTime = dc.CreatedDate,
                                                        },
                                                        IsPercentage = discount?.IsPercentage ?? false,
                                                        Name = dc.Name,
                                                        PriceLevelName = discount?.PriceLevelName,
                                                        Quantity = 1,
                                                        Reason = dc.Explanation,
                                                        Terminal = terminal,
                                                        User = new ConfigurationUser
                                                        {
                                                            Id = discountUser.Id.ToString(),
                                                            FirstName = discountUser.FirstName,
                                                            LastName = discountUser.LastName,
                                                            UserName = discountUser.UserName,
                                                        },
                                                    };
                                                })
                                                .ToList(),
                                            Gratuities = ss.AutoGratuityClones
                                                .Where(ag => ag.IsCorrected &&
                                                            !ag.IsDeleted)
                                                .Select(ag =>
                                                {
                                                    return new ReportGratuity
                                                    {
                                                        Application = application,
                                                        RevenueCenter = revenueCenter,
                                                        Id = ag.Id.ToString(),
                                                        Amount = ag.CorrectedAmount,
                                                        AuthorizedBy = new ConfigurationUser
                                                        {
                                                            Id = user.Id.ToString(),
                                                            FirstName = user.FirstName,
                                                            LastName = user.LastName,
                                                            UserName = user.UserName,
                                                        },
                                                        Rate = ag.Rate,
                                                        DateTime = new ReportDateTime
                                                        {
                                                            BusinessDate = orderBusinessDate,
                                                            CreatedDateTime = ag.CreatedDate.ToUniversalTime(),
                                                            LocalCreatedDateTime = ag.CreatedDate,
                                                        },
                                                        Name = ag.Name,
                                                        Quantity = 1,
                                                        Terminal = terminal,
                                                        User = new ConfigurationUser
                                                        {
                                                            Id = user.Id.ToString(),
                                                            FirstName = user.FirstName,
                                                            LastName = user.LastName,
                                                            UserName = user.UserName,
                                                        },
                                                        GratuityType = ag.IsManual
                                                            ? ReportGratuityType.Manual
                                                            : ReportGratuityType.Auto,
                                                    };
                                                })
                                                .ToList(),
                                            ServiceCharges = this
                                                .GetSaleReportServiceCharges(orderEvent, ss)
                                                .ToList(),
                                            Taxes = ss.TaxConfigurationClones
                                                .Where(tc => tc.IsCorrected &&
                                                            !tc.IsDeleted)
                                                .Select(tc =>
                                                {
                                                    return new ReportTax
                                                    {
                                                        Application = application,
                                                        RevenueCenter = revenueCenter,
                                                        Id = tc.Id.ToString(),
                                                        Amount = tc.CorrectedAmount,
                                                        AuthorizedBy = new ConfigurationUser
                                                        {
                                                            Id = user.Id.ToString(),
                                                            FirstName = user.FirstName,
                                                            LastName = user.LastName,
                                                            UserName = user.UserName,
                                                        },
                                                        Rate = tc.Rate,
                                                        DateTime = new ReportDateTime
                                                        {
                                                            BusinessDate = orderBusinessDate,
                                                            CreatedDateTime = ss.LastOrderedDateTime.ToUniversalTime(),
                                                            LocalCreatedDateTime = ss.LastOrderedDateTime,
                                                        },
                                                        Name = tc.Name,
                                                        Quantity = 1,
                                                        Terminal = terminal,
                                                        User = new ConfigurationUser
                                                        {
                                                            Id = user.Id.ToString(),
                                                            FirstName = user.FirstName,
                                                            LastName = user.LastName,
                                                            UserName = user.UserName,
                                                        },
                                                        IsPercentage = !tc.IsFlatFee,
                                                        TaxSource = ReportTaxSource.Product,
                                                        TaxType = tc.IsInclusiveTax
                                                            ? ReportTaxType.Inclusive
                                                            : ReportTaxType.Exclusive,
                                                    };
                                                })
                                                .Concat(ss.SurchargeConfigurationClones
                                                    .Where(scc => scc.TaxIsCorrected &&
                                                                 !scc.IsDeleted)
                                                    .Select(scc =>
                                                    {
                                                        return new ReportTax
                                                        {
                                                            Application = application,
                                                            RevenueCenter = revenueCenter,
                                                            Id = scc.Id.ToString(),
                                                            Amount = scc.CorrectedTaxAmount,
                                                            AuthorizedBy = new ConfigurationUser
                                                            {
                                                                Id = user.Id.ToString(),
                                                                FirstName = user.FirstName,
                                                                LastName = user.LastName,
                                                                UserName = user.UserName,
                                                            },
                                                            Rate = scc.TaxRate,
                                                            DateTime = new ReportDateTime
                                                            {
                                                                BusinessDate = orderBusinessDate,
                                                                CreatedDateTime = ss.LastOrderedDateTime.ToUniversalTime(),
                                                                LocalCreatedDateTime = ss.LastOrderedDateTime,
                                                            },
                                                            Name = scc.Name,
                                                            Quantity = 1,
                                                            Terminal = terminal,
                                                            User = new ConfigurationUser
                                                            {
                                                                Id = user.Id.ToString(),
                                                                FirstName = user.FirstName,
                                                                LastName = user.LastName,
                                                                UserName = user.UserName,
                                                            },
                                                            IsPercentage = true,
                                                            TaxSource = ReportTaxSource.ServiceCharge,
                                                            TaxType = ReportTaxType.Exclusive,
                                                        };
                                                    }))
                                                .ToList(),
                                        };
                                    })
                                    .ToList(),
                                Number = s.Key,
                                OrderType = order.OrderType,
                            };
                        })
                        .ToList(),
                    ChildOrderId = orderAssociation.ChildOrderId?.ToString(),
                    DateTime = new ReportDateTime
                    {
                        BusinessDate = orderBusinessDate,
                        CreatedDateTime = order.LastModifiedDateStamp.ToUniversalTime(),
                        LocalCreatedDateTime = order.LastModifiedDateStamp,
                    },
                    Number = Int64.Parse(order.HumanReadableOrderId),
                    ParentOrderId = orderAssociation.ParentOrderId?.ToString(),
                    RevenueCenter = revenueCenter,
                    Terminal = terminal,
                    GuestsCount = order.GuestCount,
                };
            }
            catch (Exception exception)
            {
                Log.Error($"{nameof(ReportOrder)} {orderEvent.Order.Id}", exception);
                throw;
            }
        }

        private IEnumerable<ReportServiceCharge> GetSaleReportServiceCharges(OrderEvent orderEvent, Sale sale) =>
            this.GetReportServiceCharges(
                orderEvent, 
                sale.SurchargeConfigurationClones, 
                sale.UserId, 
                sale.LastOrderedDateTime);

        protected IEnumerable<ReportServiceCharge> GetReportServiceCharges(
            OrderEvent orderEvent, 
            IEnumerable<SurchargeConfigurationClone> serviceChargeClones, 
            Guid userId,
            DateTime? localDateTime = null)
        {
            var revenueCenter = this.GetConfigurationRevenueCenter(orderEvent);
            
            var terminal = this.GetConfigurationTerminal(orderEvent);

            var application = new ConfigurationApplication
            {
                Id = PosConstants.APPLICATION_ID,
                Name = PosConstants.APPLICATION_NAME,
            };

            var orderBusinessDate = this.GetOrderBusinessDate(orderEvent);
            
            var users = orderEvent.Users;
            
            var user = users.Single(u => u.Id == userId);

            return serviceChargeClones
                .Where(scc => scc.IsCorrected &&
                              !scc.IsDeleted)
                .Select(scc =>
                {
                    return new ReportServiceCharge
                    {
                        Application = application,
                        RevenueCenter = revenueCenter,
                        Id = scc.Id.ToString(),
                        Amount = scc.CorrectedAmount,
                        TaxAmount = scc.CorrectedTaxAmount,
                        TaxRate = scc.TaxRate,
                        AuthorizedBy = new ConfigurationUser
                        {
                            Id = user.Id.ToString(),
                            FirstName = user.FirstName,
                            LastName = user.LastName,
                            UserName = user.UserName,
                        },
                        Rate = scc.Rate,
                        DateTime = new ReportDateTime
                        {
                            BusinessDate = orderBusinessDate,
                            CreatedDateTime = localDateTime?.ToUniversalTime() ?? scc.LocalAppliedDateTime,
                            LocalCreatedDateTime = localDateTime ?? scc.LocalAppliedDateTime,
                        },
                        Name = scc.Name,
                        Quantity = 1,
                        Terminal = terminal,
                        User = new ConfigurationUser
                        {
                            Id = user.Id.ToString(),
                            FirstName = user.FirstName,
                            LastName = user.LastName,
                            UserName = user.UserName,
                        },
                        IsPercentage = !scc.IsFlatFee,
                        CheckNumber = scc.CheckNumber,
                    };
                });
        }

        private DateTime GetOrderBusinessDate(OrderEvent orderEvent)
        {
            var order = orderEvent.Order;
            
            var orderBusinessDate = order.IsClosed
                ? order.ClosedDateStamp.GetBusinessDate(orderEvent.BusinessStartTime)
                : order.OpenDateStamp.GetBusinessDate(orderEvent.BusinessStartTime);
            
            return orderBusinessDate;
        }

        private ConfigurationTerminal GetConfigurationTerminal(OrderEvent orderEvent)
        {
            var terminal = new ConfigurationTerminal
            {
                Id = orderEvent.TerminalId.ToString(),
                Name = orderEvent.TerminalName,
            };
            
            return terminal;
        }

        private ConfigurationRevenueCenter GetConfigurationRevenueCenter(OrderEvent orderEvent)
        {
            var revenueCenter = new ConfigurationRevenueCenter
            {
                ProfitCenterGL = orderEvent.ProfitCenterGL,
                Id = orderEvent.ProfitCenterId.ToString(),
                Name = orderEvent.ProfitCenterName,
                Site = new ConfigurationSite
                {
                    Id = orderEvent.PropertyId.ToString(),
                    Name = orderEvent.PropertyName,
                    TimeZone = orderEvent.TimeZone,
                    PropertyGL = orderEvent.PropertyGL,
                    Enterprise = new ConfigurationEnterprise
                    {
                        Id = orderEvent.EnterpriseId.ToString(),
                        Name = orderEvent.EnterpriseName,
                    },
                },
            };

            return revenueCenter;
        }

        private string GetTransactionDetails(Transaction transaction)
        {
            var titleBuilder = new StringBuilder();

            var transactionResponses = transaction.TransactionResponses.OrderByDescending(tr => tr.CreatedDate);

            if (transaction.TenderType.Tender.PaymentType == PaymentType.CreditDebit)
            {
                var accountNumber = transactionResponses.FirstOrDefault(tr => !string.IsNullOrEmpty(tr.AccountNumber))?.AccountNumber;

                titleBuilder.AppendWhen($"{accountNumber} ", () => !string.IsNullOrEmpty(accountNumber));
            }
            else
            {
                var account = transaction.ExtendedData?.FromJson<Account>();

                titleBuilder
                    .AppendWhen($"{account?.DisplayName} ", () => !string.IsNullOrEmpty(account?.DisplayName))
                    .AppendWhen($"{account?.AccountId} ", () => !string.IsNullOrEmpty(account?.AccountId))
                    .AppendWhen($"{account?.CardNumber} ", () => !string.IsNullOrEmpty(account?.CardNumber));

                var accountNumber = transactionResponses.FirstOrDefault(tr => !string.IsNullOrEmpty(tr.AccountNumber))?.AccountNumber;

                titleBuilder.AppendWhen(
                    $"{accountNumber} ",
                    () => string.IsNullOrEmpty(titleBuilder.ToString()) && !string.IsNullOrEmpty(accountNumber));
            }

            titleBuilder.AppendWhen(transaction.CrossReference, () => !string.IsNullOrEmpty(transaction.CrossReference));

            var transactionName = this.GetTransactionName(transaction);
            var transactionNameSection = string.IsNullOrEmpty(titleBuilder.ToString())
                ? transactionName
                : $"{transactionName} - ";

            titleBuilder.Insert(0, transactionNameSection);

            return titleBuilder
                .ToString()
                .TrimEnd();
        }

        private string GetTransactionName(Transaction transaction)
        {
            var transactionName = transaction.TenderType.Name;

            if (transaction.TenderType.Tender.PaymentType == PaymentType.CreditDebit)
            {
                var cardType = transaction.TransactionResponses
                    .OrderByDescending(tr => tr.CreatedDate)
                    .FirstOrDefault(tr => !string.IsNullOrEmpty(tr.CardType))?.CardType;

                transactionName = !string.IsNullOrEmpty(cardType)
                    ? cardType
                    : transactionName;
            }
            else if (transaction.HouseAccountGroup != null)
            {
                transactionName = !string.IsNullOrEmpty(transaction.HouseAccountGroup.Name)
                    ? transaction.HouseAccountGroup.Name
                    : transactionName;
            }

            return transactionName;
        }
       
    }
}
