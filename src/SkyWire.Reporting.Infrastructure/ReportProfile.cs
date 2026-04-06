using AutoMapper;
using SkyWire.Reporting.Models;
using System;
using System.Linq;

namespace SkyWire.Reporting.Infrastructure
{
    public class ReportProfile : Profile
    {
        public ReportProfile()
        {
            base
                .CreateMap<ReportOrder, Terminal>()
                .ForMember(d => d.Id, o => o.Ignore())
                .ForMember(d => d.ApplicationId, o => o.MapFrom(s => s.Application.Id))
                .ForMember(d => d.ApplicationName, o => o.MapFrom(s => s.Application.Name))
                .ForMember(d => d.EnterpriseObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Id))
                .ForMember(d => d.EnterpriseName, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Name))
                .ForMember(d => d.SiteObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Id))
                .ForMember(d => d.SiteName, o => o.MapFrom(s => s.RevenueCenter.Site.Name))
                .ForMember(d => d.RevenueCenterName, o => o.MapFrom(s => s.RevenueCenter.Name))
                .ForMember(d => d.RevenueCenterObjectId, o => o.MapFrom(s => s.RevenueCenter.Id))
                .ForMember(d => d.ObjectId, o => o.MapFrom(s => s.Terminal.Id))
                .ForMember(d => d.Name, o => o.MapFrom(s => s.Terminal.Name));

            base.CreateMap<ReportTip, Terminal>()
                .ForMember(d => d.Id, o => o.Ignore())
                .ForMember(d => d.ApplicationId, o => o.MapFrom(s => s.Application.Id))
                .ForMember(d => d.ApplicationName, o => o.MapFrom(s => s.Application.Name))
                .ForMember(d => d.EnterpriseObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Id))
                .ForMember(d => d.EnterpriseName, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Name))
                .ForMember(d => d.SiteObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Id))
                .ForMember(d => d.SiteName, o => o.MapFrom(s => s.RevenueCenter.Site.Name))
                .ForMember(d => d.RevenueCenterName, o => o.MapFrom(s => s.RevenueCenter.Name))
                .ForMember(d => d.RevenueCenterObjectId, o => o.MapFrom(s => s.RevenueCenter.Id))
                .ForMember(d => d.ObjectId, o => o.MapFrom(s => s.Terminal.Id))
                .ForMember(d => d.Name, o => o.MapFrom(s => s.Terminal.Name));

            base.CreateMap<ReportOrder, RevenueCenter>()
                .ForMember(d => d.Id, o => o.Ignore())
                .ForMember(d => d.ApplicationId, o => o.MapFrom(s => s.Application.Id))
                .ForMember(d => d.ApplicationName, o => o.MapFrom(s => s.Application.Name))
                .ForMember(d => d.EnterpriseObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Id))
                .ForMember(d => d.EnterpriseName, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Name))
                .ForMember(d => d.SiteObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Id))
                .ForMember(d => d.SiteName, o => o.MapFrom(s => s.RevenueCenter.Site.Name))
                .ForMember(d => d.ObjectId, o => o.MapFrom(s => s.RevenueCenter.Id))
                .ForMember(d => d.Name, o => o.MapFrom(s => s.RevenueCenter.Name))
                .ForMember(d => d.ProfitCenterGL, o => o.MapFrom(s => s.RevenueCenter.ProfitCenterGL))
                .ForMember(d => d.PropertyGL, o => o.MapFrom(s => s.RevenueCenter.Site.PropertyGL))
                ;

            base.CreateMap<ReportTip, RevenueCenter>()
                .ForMember(d => d.Id, o => o.Ignore())
                .ForMember(d => d.ApplicationId, o => o.MapFrom(s => s.Application.Id))
                .ForMember(d => d.ApplicationName, o => o.MapFrom(s => s.Application.Name))
                .ForMember(d => d.EnterpriseObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Id))
                .ForMember(d => d.EnterpriseName, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Name))
                .ForMember(d => d.SiteObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Id))
                .ForMember(d => d.SiteName, o => o.MapFrom(s => s.RevenueCenter.Site.Name))
                .ForMember(d => d.ObjectId, o => o.MapFrom(s => s.RevenueCenter.Id))
                .ForMember(d => d.Name, o => o.MapFrom(s => s.RevenueCenter.Name))
                .ForMember(d => d.ProfitCenterGL, o => o.MapFrom(s => s.RevenueCenter.ProfitCenterGL))
                .ForMember(d => d.PropertyGL, o => o.MapFrom(s => s.RevenueCenter.Site.PropertyGL))
                ;

            base.CreateMap<ReportTip, Tip>()
                .ForMember(d => d.Id, o => o.Ignore())
                .ForMember(d => d.OwnerFirstName, o => o.MapFrom(s => s.OwnerUser.FirstName))
                .ForMember(d => d.OwnerLastName, o => o.MapFrom(s => s.OwnerUser.LastName))
                .ForMember(d => d.OwnerUserName, o => o.MapFrom(s => s.OwnerUser.UserName))
                .ForMember(d => d.OwnerObjectId, o => o.MapFrom(s => s.OwnerUser.Id))
                .ForMember(d => d.AffectedFirstName, o => o.MapFrom(s => s.AffectedUser.FirstName))
                .ForMember(d => d.AffectedLastName, o => o.MapFrom(s => s.AffectedUser.LastName))
                .ForMember(d => d.AffectedUserName, o => o.MapFrom(s => s.AffectedUser.UserName))
                .ForMember(d => d.AffectedObjectId, o => o.MapFrom(s => s.AffectedUser.Id))
                .ForMember(d => d.AuthorizedByFirstName, o => o.MapFrom(s => s.AuthorizedBy.FirstName))
                .ForMember(d => d.AuthorizedByLastName, o => o.MapFrom(s => s.AuthorizedBy.LastName))
                .ForMember(d => d.AuthorizedByUserName, o => o.MapFrom(s => s.AuthorizedBy.UserName))
                .ForMember(d => d.AuthorizedByObjectId, o => o.MapFrom(s => s.AuthorizedBy.Id))
                .ForMember(d => d.BusinessDate, o => o.MapFrom(s => s.DateTime.BusinessDate))
                .ForMember(d => d.CreatedDateTime, o => o.MapFrom(s => s.DateTime.CreatedDateTime))
                .ForMember(d => d.LocalCreatedDateTime, o => o.MapFrom(s => s.DateTime.LocalCreatedDateTime))
                .ForMember(d => d.EnterpriseName, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Name))
                .ForMember(d => d.EnterpriseObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Id))
                .ForMember(d => d.SiteName, o => o.MapFrom(s => s.RevenueCenter.Site.Name))
                .ForMember(d => d.SiteObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Id))
                .ForMember(d => d.RevenueCenterName, o => o.MapFrom(s => s.RevenueCenter.Name))
                .ForMember(d => d.RevenueCenterObjectId, o => o.MapFrom(s => s.RevenueCenter.Id))
                .ForMember(d => d.TerminalName, o => o.MapFrom(s => s.Terminal.Name))
                .ForMember(d => d.TerminalObjectId, o => o.MapFrom(s => s.Terminal.Id))
                .ForMember(d => d.TipType, o => o.MapFrom(s => s.TipType.ToString()))
                .ForMember(d => d.TipStatus, o => o.MapFrom(s => s.TipStatus.ToString()))
                .ForMember(d => d.ObjectId, o => o.MapFrom(s => s.Id))
                ;

            base.CreateMap<ReportCheck, OpenCheck>()
                .ForMember(d => d.Id, o => o.Ignore())
                .ForMember(d => d.OrderNumber, o => o.Ignore())
                .ForMember(d => d.OrderObjectId, o => o.Ignore())
                .ForMember(d => d.AutoGratuitiesTotal, o => o.MapFrom(s => s.AutoGratuitiesTotal()))
                .ForMember(d => d.CompsTotal, o => o.MapFrom(s => s.CompsTotal()))
                .ForMember(d => d.DiscountsTotal, o => o.MapFrom(s => s.DiscountsTotal()))
                .ForMember(d => d.ExclusiveTaxesTotal, o => o.MapFrom(s => s.ProductExclusiveTaxesTotal()))
                .ForMember(d => d.FirstName, o => o.MapFrom(s => s.User.FirstName))
                .ForMember(d => d.GrossSalesTotal, o => o.MapFrom(s => s.GrossSalesTotal()))
                .ForMember(d => d.InclusiveTaxesTotal, o => o.MapFrom(s => s.ProductInclusiveTaxesTotal()))
                .ForMember(d => d.IsNonSalesRevenueTotal, o => o.MapFrom(s => s.IsNonSalesRevenueTotal()))
                .ForMember(d => d.LastName, o => o.MapFrom(s => s.User.LastName))
                .ForMember(d => d.ManualGratuitiesTotal, o => o.MapFrom(s => s.ManualGratuitiesTotal()))
                .ForMember(d => d.NetSalesTotal, o => o.MapFrom(s => s.NetSalesTotal()))
                .ForMember(d => d.ServiceChargesTotal, o => o.MapFrom(s => s.ServiceChargeTotals()))
                .ForMember(d => d.UserObjectId, o => o.MapFrom(s => s.User.Id))
                .ForMember(d => d.UserName, o => o.MapFrom(s => s.User.UserName))
                .ForMember(d => d.VoidsTotal, o => o.MapFrom(s => s.VoidsTotal()))
                .ForMember(d => d.ObjectId, o => o.MapFrom(s => s.Id))
                .ForMember(d => d.PaymentTotals, o => o.MapFrom(s => s.PaymentsTotal()))
                .ForMember(d => d.EnterpriseObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Id))
                .ForMember(d => d.EnterpriseName, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Name))
                .ForMember(d => d.SiteObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Id))
                .ForMember(d => d.SiteName, o => o.MapFrom(s => s.RevenueCenter.Site.Name))
                .ForMember(d => d.TimeZone, o => o.MapFrom(s => s.RevenueCenter.Site.TimeZone))
                .ForMember(d => d.RevenueCenterObjectId, o => o.MapFrom(s => s.RevenueCenter.Id))
                .ForMember(d => d.RevenueCenterName, o => o.MapFrom(s => s.RevenueCenter.Name))
                .ForMember(d => d.TerminalObjectId, o => o.MapFrom(s => s.Terminal.Id))
                .ForMember(d => d.TerminalName, o => o.MapFrom(s => s.Terminal.Name))
                .ForMember(d => d.CreatedDateTime, o => o.MapFrom(s => s.OpenDateTime))
                .ForMember(d => d.LocalCreatedDateTime, o => o.MapFrom(s => s.LocalOpenDateTime))
                .ForMember(d => d.BusinessDate, o => o.MapFrom(s => s.BusinessDate))
                .ForMember(d => d.OpenCheckPayments, o => o.MapFrom(s => s.Payments))
                ;

            base.CreateMap<ReportPayment, OpenCheckPayment>()
                .ForMember(d => d.Id, o => o.Ignore())
                .ForMember(d => d.BusinessDate, o => o.MapFrom(s => s.DateTime.BusinessDate))
                .ForMember(d => d.CreatedDateTime, o => o.MapFrom(s => s.DateTime.CreatedDateTime))
                .ForMember(d => d.EnterpriseObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Id))
                .ForMember(d => d.EnterpriseName, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Name))
                .ForMember(d => d.SiteObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Id))
                .ForMember(d => d.SiteName, o => o.MapFrom(s => s.RevenueCenter.Site.Name))
                .ForMember(d => d.RevenueCenterObjectId, o => o.MapFrom(s => s.RevenueCenter.Id))
                .ForMember(d => d.RevenueCenterName, o => o.MapFrom(s => s.RevenueCenter.Name))
                .ForMember(d => d.TerminalObjectId, o => o.MapFrom(s => s.Terminal.Id))
                .ForMember(d => d.TerminalName, o => o.MapFrom(s => s.Terminal.Name))
                .ForMember(d => d.FirstName, o => o.MapFrom(s => s.User.FirstName))
                .ForMember(d => d.LastName, o => o.MapFrom(s => s.User.LastName))
                .ForMember(d => d.UserObjectId, o => o.MapFrom(s => s.User.Id))
                .ForMember(d => d.UserName, o => o.MapFrom(s => s.User.UserName))
                .ForMember(d => d.TipOwnerFirstName, o => o.MapFrom(s => s.TipOwner.FirstName))
                .ForMember(d => d.TipOwnerLastName, o => o.MapFrom(s => s.TipOwner.LastName))
                .ForMember(d => d.TipOwnerUserObjectId, o => o.MapFrom(s => s.TipOwner.Id))
                .ForMember(d => d.TipOwnerUserName, o => o.MapFrom(s => s.TipOwner.UserName))
                .ForMember(d => d.AmountOwnerFirstName, o => o.MapFrom(s => s.AmountOwner.FirstName))
                .ForMember(d => d.AmountOwnerLastName, o => o.MapFrom(s => s.AmountOwner.LastName))
                .ForMember(d => d.AmountOwnerUserObjectId, o => o.MapFrom(s => s.AmountOwner.Id))
                .ForMember(d => d.AmountOwnerUserName, o => o.MapFrom(s => s.AmountOwner.UserName))
                .ForMember(d => d.ObjectId, o => o.MapFrom(s => s.Id))
                .ForMember(d => d.LocalCreatedDateTime, o => o.MapFrom(s => s.DateTime.LocalCreatedDateTime))
                .ForMember(d => d.ApplicationId, o => o.MapFrom(s => s.Application.Id))
                .ForMember(d => d.ApplicationName, o => o.MapFrom(s => s.Application.Name))
                .ForMember(d => d.EnterpriseObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Id))
                .ForMember(d => d.EnterpriseName, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Name))
                .ForMember(d => d.SiteObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Id))
                .ForMember(d => d.SiteName, o => o.MapFrom(s => s.RevenueCenter.Site.Name))
                .ForMember(d => d.TimeZone, o => o.MapFrom(s => s.RevenueCenter.Site.TimeZone))
                .ForMember(d => d.RevenueCenterObjectId, o => o.MapFrom(s => s.RevenueCenter.Id))
                .ForMember(d => d.RevenueCenterName, o => o.MapFrom(s => s.RevenueCenter.Name))
                .ForMember(d => d.TerminalObjectId, o => o.MapFrom(s => s.Terminal.Id))
                .ForMember(d => d.TerminalName, o => o.MapFrom(s => s.Terminal.Name));

            base.CreateMap<ReportOrder, Order>()
                .ForMember(d => d.Id, o => o.Ignore())
                .ForMember(d => d.BusinessDate, o => o.MapFrom(s => s.DateTime.BusinessDate))
                .ForMember(d => d.CreatedDateTime, o => o.MapFrom(s => s.DateTime.CreatedDateTime))
                .ForMember(d => d.EnterpriseObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Id))
                .ForMember(d => d.EnterpriseName, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Name))
                .ForMember(d => d.SiteObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Id))
                .ForMember(d => d.SiteName, o => o.MapFrom(s => s.RevenueCenter.Site.Name))
                .ForMember(d => d.RevenueCenterObjectId, o => o.MapFrom(s => s.RevenueCenter.Id))
                .ForMember(d => d.RevenueCenterName, o => o.MapFrom(s => s.RevenueCenter.Name))
                .ForMember(d => d.TerminalObjectId, o => o.MapFrom(s => s.Terminal.Id))
                .ForMember(d => d.TerminalName, o => o.MapFrom(s => s.Terminal.Name))
                .ForMember(d => d.TimeZone, o => o.MapFrom(s => s.RevenueCenter.Site.TimeZone))
                .ForMember(d => d.ObjectId, o => o.MapFrom(s => s.Id))
                .ForMember(d => d.LocalCreatedDateTime, o => o.MapFrom(s => s.DateTime.LocalCreatedDateTime))
                .ForMember(d => d.ParentOrderObjectId, o => o.MapFrom(s => s.ParentOrderId))
                .ForMember(d => d.ChildOrderObjectId, o => o.MapFrom(s => s.ChildOrderId))
                .ForMember(d => d.ApplicationId, o => o.MapFrom(s => s.Application.Id))
                .ForMember(d => d.ApplicationName, o => o.MapFrom(s => s.Application.Name))
                .ForMember(d => d.CloseType, o => o.MapFrom(s => (int?)s.CloseType))
                .AfterMap((src, dest) =>
                {
                    // HACK: There is an issue when posting multiple orders with service charges in a single commit.
                    // For some reason entity framework is unable to work out the relationships correctly and we
                    // need to manually assign the navigation properties. When adding a single order and committing
                    // it works without any issues, it is only when posting more than one that the issue occurs (very strange).
                    foreach (var check in dest.Checks)
                    {
                        check.ServiceCharges
                            .ToList()
                            .ForEach(sc =>
                            {
                                sc.Order = dest;
                                sc.Check = check;
                            });
            
                        foreach (var sale in check.Sales)
                        {
                            sale.ServiceCharges
                                .ToList()
                                .ForEach(sc =>
                                {
                                    sc.Order = dest;
                                    sc.Check = check;
                                    sc.Sale = sale;
                                });
                        }
                    }    
                });

            base.CreateMap<ReportCheck, Check>()
                .ForMember(d => d.Id, o => o.Ignore())
                .ForMember(d => d.AllGratuityTotals, o => o.MapFrom(s => s.AllGratuityTotals()))
                .ForMember(d => d.AllTaxTotals, o => o.MapFrom(s => s.AllTaxTotals()))
                .ForMember(d => d.AllTaxesCount, o => o.MapFrom(s => s.AllTaxesCount()))
                .ForMember(d => d.AutoGratuitiesCount, o => o.MapFrom(s => s.AutoGratuitiesCount()))
                .ForMember(d => d.AutoGratuitiesTotal, o => o.MapFrom(s => s.AutoGratuitiesTotal()))
                .ForMember(d => d.AuthorizedByFirstName, o => o.MapFrom(s => s.AuthorizedBy == null
                    ? null 
                    : s.AuthorizedBy.FirstName))
                .ForMember(d => d.AuthorizedByLastName, o => o.MapFrom(s => s.AuthorizedBy == null
                    ? null 
                    : s.AuthorizedBy.LastName))
                .ForMember(d => d.AuthorizedByUserName, o => o.MapFrom(s => s.AuthorizedBy == null
                    ? null 
                    : s.AuthorizedBy.UserName))
                .ForMember(d => d.CompsCount, o => o.MapFrom(s => s.CompsCount()))
                .ForMember(d => d.CompsTotal, o => o.MapFrom(s => s.CompsTotal()))
                .ForMember(d => d.DiscountsCount, o => o.MapFrom(s => s.DiscountsCount()))
                .ForMember(d => d.DiscountsTotal, o => o.MapFrom(s => s.DiscountsTotal()))
                .ForMember(d => d.ExclusiveTaxesCount, o => o.MapFrom(s => s.ProductExclusiveTaxesCount()))
                .ForMember(d => d.ExclusiveTaxesTotal, o => o.MapFrom(s => s.ProductExclusiveTaxesTotal()))
                .ForMember(d => d.FirstName, o => o.MapFrom(s => s.User.FirstName))
                .ForMember(d => d.GrossSalesTotal, o => o.MapFrom(s => s.GrossSalesTotal()))
                .ForMember(d => d.InclusiveTaxesCount, o => o.MapFrom(s => s.ProductInclusiveTaxesCount()))
                .ForMember(d => d.InclusiveTaxesTotal, o => o.MapFrom(s => s.ProductInclusiveTaxesTotal()))
                .ForMember(d => d.IsNonSalesRevenueTotal, o => o.MapFrom(s => s.IsNonSalesRevenueTotal()))
                .ForMember(d => d.LastName, o => o.MapFrom(s => s.User.LastName))
                .ForMember(d => d.ManualGratuitiesCount, o => o.MapFrom(s => s.ManualGratuitiesCount()))
                .ForMember(d => d.ManualGratuitiesTotal, o => o.MapFrom(s => s.ManualGratuitiesTotal()))
                .ForMember(d => d.NetSalesTotal, o => o.MapFrom(s => s.NetSalesTotal()))
                .ForMember(d => d.PaymentsTotal, o => o.MapFrom(s => s.PaymentsTotal()))
                .ForMember(d => d.SalesCount, o => o.MapFrom(s => s.SalesCount()))
                .ForMember(d => d.ServiceChargesCount, o => o.MapFrom(s => s.ServiceChargesCount()))
                .ForMember(d => d.ServiceChargesTotal, o => o.MapFrom(s => s.ServiceChargeTotals()))
                .ForMember(d => d.ServiceChargeTaxesCount, o => o.MapFrom(s => s.ServiceChargeExlusiveTaxesCount()))
                .ForMember(d => d.ServiceChargeTaxesTotal, o => o.MapFrom(s => s.ServiceChargeExclusiveTaxesTotal()))
                .ForMember(d => d.TipsTotal, o => o.MapFrom(s => s.TipsTotal()))
                .ForMember(d => d.UserObjectId, o => o.MapFrom(s => s.User.Id))
                .ForMember(d => d.UserName, o => o.MapFrom(s => s.User.UserName))
                .ForMember(d => d.VoidsCount, o => o.MapFrom(s => s.VoidsCount()))
                .ForMember(d => d.VoidsTotal, o => o.MapFrom(s => s.VoidsTotal()))
                .ForMember(d => d.ObjectId, o => o.MapFrom(s => s.Id))
                .ForMember(d => d.EnterpriseObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Id))
                .ForMember(d => d.EnterpriseName, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Name))
                .ForMember(d => d.SiteObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Id))
                .ForMember(d => d.SiteName, o => o.MapFrom(s => s.RevenueCenter.Site.Name))
                .ForMember(d => d.RevenueCenterObjectId, o => o.MapFrom(s => s.RevenueCenter.Id))
                .ForMember(d => d.RevenueCenterName, o => o.MapFrom(s => s.RevenueCenter.Name))
                .ForMember(d => d.TerminalObjectId, o => o.MapFrom(s => s.Terminal.Id))
                .ForMember(d => d.TerminalName, o => o.MapFrom(s => s.Terminal.Name))
                .ForMember(d => d.OrderType, o => o.MapFrom(s => s.OrderType))
                .ForMember(d => d.TerminalType, o => o.MapFrom(s => s.TerminalType))
                ;

            base.CreateMap<ReportSale, Sale>()
                .ForMember(d => d.Id, o => o.Ignore())
                .ForMember(d => d.AuthorizedByFirstName, o => o.MapFrom(s => s.AuthorizedBy == null
                    ? null 
                    : s.AuthorizedBy.FirstName))
                .ForMember(d => d.AuthorizedByLastName, o => o.MapFrom(s => s.AuthorizedBy == null
                    ? null 
                    : s.AuthorizedBy.LastName))
                .ForMember(d => d.AuthorizedByUserName, o => o.MapFrom(s => s.AuthorizedBy == null
                    ? null 
                    : s.AuthorizedBy.UserName))
                .ForMember(d => d.BusinessDate, o => o.MapFrom(s => s.DateTime.BusinessDate))
                .ForMember(d => d.CreatedDateTime, o => o.MapFrom(s => s.DateTime.CreatedDateTime))
                .ForMember(d => d.FirstName, o => o.MapFrom(s => s.User.FirstName))
                .ForMember(d => d.LastName, o => o.MapFrom(s => s.User.LastName))
                .ForMember(d => d.NetSales, o => o.MapFrom(s => s.NetSales()))
                .ForMember(d => d.GrossSales, o => o.MapFrom(s => s.GrossSales()))
                .ForMember(d => d.TerminalObjectId, o => o.MapFrom(s => s.Terminal.Id))
                .ForMember(d => d.TerminalName, o => o.MapFrom(s => s.Terminal.Name))
                .ForMember(d => d.UserObjectId, o => o.MapFrom(s => s.User.Id))
                .ForMember(d => d.UserName, o => o.MapFrom(s => s.User.UserName))
                .ForMember(d => d.SaleType, o => o.MapFrom(s => s.SaleType.ToString()))
                .ForMember(d => d.SaleStatus, o => o.MapFrom(s => s.SaleStatus.ToString()))
                .ForMember(d => d.ObjectId, o => o.MapFrom(s => s.Id))
                .ForMember(d => d.LocalCreatedDateTime, o => o.MapFrom(s => s.DateTime.LocalCreatedDateTime))
                .ForMember(d => d.ApplicationId, o => o.MapFrom(s => s.Application.Id))
                .ForMember(d => d.ApplicationName, o => o.MapFrom(s => s.Application.Name))
                .ForMember(d => d.EnterpriseObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Id))
                .ForMember(d => d.EnterpriseName, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Name))
                .ForMember(d => d.SiteObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Id))
                .ForMember(d => d.SiteName, o => o.MapFrom(s => s.RevenueCenter.Site.Name))
                .ForMember(d => d.RevenueCenterObjectId, o => o.MapFrom(s => s.RevenueCenter.Id))
                .ForMember(d => d.RevenueCenterName, o => o.MapFrom(s => s.RevenueCenter.Name))
                .ForMember(d => d.TerminalObjectId, o => o.MapFrom(s => s.Terminal.Id))
                .ForMember(d => d.TerminalName, o => o.MapFrom(s => s.Terminal.Name))
                ;

            base.CreateMap<ReportGratuity, Gratuity>()
                .ForMember(d => d.Id, o => o.Ignore())
                .ForMember(d => d.AuthorizedByFirstName, o => o.MapFrom(s => s.AuthorizedBy == null
                    ? null 
                    : s.AuthorizedBy.FirstName))
                .ForMember(d => d.AuthorizedByLastName, o => o.MapFrom(s => s.AuthorizedBy == null
                    ? null 
                    : s.AuthorizedBy.LastName))
                .ForMember(d => d.AuthorizedByUserName, o => o.MapFrom(s => s.AuthorizedBy == null
                    ? null 
                    : s.AuthorizedBy.UserName))
                .ForMember(d => d.BusinessDate, o => o.MapFrom(s => s.DateTime.BusinessDate))
                .ForMember(d => d.CreatedDateTime, o => o.MapFrom(s => s.DateTime.CreatedDateTime))
                .ForMember(d => d.FirstName, o => o.MapFrom(s => s.User.FirstName))
                .ForMember(d => d.LastName, o => o.MapFrom(s => s.User.LastName))
                .ForMember(d => d.TerminalObjectId, o => o.MapFrom(s => s.Terminal.Id))
                .ForMember(d => d.TerminalName, o => o.MapFrom(s => s.Terminal.Name))
                .ForMember(d => d.UserObjectId, o => o.MapFrom(s => s.User.Id))
                .ForMember(d => d.UserName, o => o.MapFrom(s => s.User.UserName))
                .ForMember(d => d.GratuityType, o => o.MapFrom(s => s.GratuityType.ToString()))
                .ForMember(d => d.ObjectId, o => o.MapFrom(s => s.Id))
                .ForMember(d => d.LocalCreatedDateTime, o => o.MapFrom(s => s.DateTime.LocalCreatedDateTime))
                .ForMember(d => d.ApplicationId, o => o.MapFrom(s => s.Application.Id))
                .ForMember(d => d.ApplicationName, o => o.MapFrom(s => s.Application.Name))
                .ForMember(d => d.EnterpriseObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Id))
                .ForMember(d => d.EnterpriseName, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Name))
                .ForMember(d => d.SiteObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Id))
                .ForMember(d => d.SiteName, o => o.MapFrom(s => s.RevenueCenter.Site.Name))
                .ForMember(d => d.RevenueCenterObjectId, o => o.MapFrom(s => s.RevenueCenter.Id))
                .ForMember(d => d.RevenueCenterName, o => o.MapFrom(s => s.RevenueCenter.Name))
                .ForMember(d => d.TerminalObjectId, o => o.MapFrom(s => s.Terminal.Id))
                .ForMember(d => d.TerminalName, o => o.MapFrom(s => s.Terminal.Name))
                ;

            base.CreateMap<ReportDiscount, Discount>()
                .ForMember(d => d.Id, o => o.Ignore())
                .ForMember(d => d.AuthorizedByFirstName, o => o.MapFrom(s => s.AuthorizedBy == null
                    ? null 
                    : s.AuthorizedBy.FirstName))
                .ForMember(d => d.AuthorizedByLastName, o => o.MapFrom(s => s.AuthorizedBy == null
                    ? null 
                    : s.AuthorizedBy.LastName))
                .ForMember(d => d.AuthorizedByUserName, o => o.MapFrom(s => s.AuthorizedBy == null
                    ? null 
                    : s.AuthorizedBy.UserName))
                .ForMember(d => d.BusinessDate, o => o.MapFrom(s => s.DateTime.BusinessDate))
                .ForMember(d => d.CreatedDateTime, o => o.MapFrom(s => s.DateTime.CreatedDateTime))
                .ForMember(d => d.FirstName, o => o.MapFrom(s => s.User.FirstName))
                .ForMember(d => d.LastName, o => o.MapFrom(s => s.User.LastName))
                .ForMember(d => d.TerminalObjectId, o => o.MapFrom(s => s.Terminal.Id))
                .ForMember(d => d.TerminalName, o => o.MapFrom(s => s.Terminal.Name))
                .ForMember(d => d.UserObjectId, o => o.MapFrom(s => s.User.Id))
                .ForMember(d => d.UserName, o => o.MapFrom(s => s.User.UserName))
                .ForMember(d => d.ObjectId, o => o.MapFrom(s => s.Id))
                .ForMember(d => d.LocalCreatedDateTime, o => o.MapFrom(s => s.DateTime.LocalCreatedDateTime))
                .ForMember(d => d.ApplicationId, o => o.MapFrom(s => s.Application.Id))
                .ForMember(d => d.ApplicationName, o => o.MapFrom(s => s.Application.Name))
                .ForMember(d => d.EnterpriseObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Id))
                .ForMember(d => d.EnterpriseName, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Name))
                .ForMember(d => d.SiteObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Id))
                .ForMember(d => d.SiteName, o => o.MapFrom(s => s.RevenueCenter.Site.Name))
                .ForMember(d => d.RevenueCenterObjectId, o => o.MapFrom(s => s.RevenueCenter.Id))
                .ForMember(d => d.RevenueCenterName, o => o.MapFrom(s => s.RevenueCenter.Name))
                .ForMember(d => d.TerminalObjectId, o => o.MapFrom(s => s.Terminal.Id))
                .ForMember(d => d.TerminalName, o => o.MapFrom(s => s.Terminal.Name))
                ;

            base.CreateMap<ReportServiceCharge, ServiceCharge>()
                .ForMember(d => d.Id, o => o.Ignore())
                .ForMember(d => d.AuthorizedByFirstName, o => o.MapFrom(s => s.AuthorizedBy == null
                    ? null 
                    : s.AuthorizedBy.FirstName))
                .ForMember(d => d.AuthorizedByLastName, o => o.MapFrom(s => s.AuthorizedBy == null
                    ? null 
                    : s.AuthorizedBy.LastName))
                .ForMember(d => d.AuthorizedByUserName, o => o.MapFrom(s => s.AuthorizedBy == null
                    ? null 
                    : s.AuthorizedBy.UserName))
                .ForMember(d => d.BusinessDate, o => o.MapFrom(s => s.DateTime.BusinessDate))
                .ForMember(d => d.CreatedDateTime, o => o.MapFrom(s => s.DateTime.CreatedDateTime))
                .ForMember(d => d.FirstName, o => o.MapFrom(s => s.User.FirstName))
                .ForMember(d => d.LastName, o => o.MapFrom(s => s.User.LastName))
                .ForMember(d => d.TerminalObjectId, o => o.MapFrom(s => s.Terminal.Id))
                .ForMember(d => d.TerminalName, o => o.MapFrom(s => s.Terminal.Name))
                .ForMember(d => d.UserObjectId, o => o.MapFrom(s => s.User.Id))
                .ForMember(d => d.UserName, o => o.MapFrom(s => s.User.UserName))
                .ForMember(d => d.ObjectId, o => o.MapFrom(s => s.Id))
                .ForMember(d => d.LocalCreatedDateTime, o => o.MapFrom(s => s.DateTime.LocalCreatedDateTime))
                .ForMember(d => d.ApplicationId, o => o.MapFrom(s => s.Application.Id))
                .ForMember(d => d.ApplicationName, o => o.MapFrom(s => s.Application.Name))
                .ForMember(d => d.EnterpriseObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Id))
                .ForMember(d => d.EnterpriseName, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Name))
                .ForMember(d => d.SiteObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Id))
                .ForMember(d => d.SiteName, o => o.MapFrom(s => s.RevenueCenter.Site.Name))
                .ForMember(d => d.RevenueCenterObjectId, o => o.MapFrom(s => s.RevenueCenter.Id))
                .ForMember(d => d.RevenueCenterName, o => o.MapFrom(s => s.RevenueCenter.Name))
                .ForMember(d => d.TerminalObjectId, o => o.MapFrom(s => s.Terminal.Id))
                .ForMember(d => d.TerminalName, o => o.MapFrom(s => s.Terminal.Name))
                ;

            base.CreateMap<ReportTax, Tax>()
                .ForMember(d => d.Id, o => o.Ignore())
                .ForMember(d => d.AuthorizedByFirstName, o => o.MapFrom(s => s.AuthorizedBy == null
                    ? null 
                    : s.AuthorizedBy.FirstName))
                .ForMember(d => d.AuthorizedByLastName, o => o.MapFrom(s => s.AuthorizedBy == null
                    ? null 
                    : s.AuthorizedBy.LastName))
                .ForMember(d => d.AuthorizedByUserName, o => o.MapFrom(s => s.AuthorizedBy == null
                    ? null 
                    : s.AuthorizedBy.UserName))
                .ForMember(d => d.BusinessDate, o => o.MapFrom(s => s.DateTime.BusinessDate))
                .ForMember(d => d.CreatedDateTime, o => o.MapFrom(s => s.DateTime.CreatedDateTime))
                .ForMember(d => d.FirstName, o => o.MapFrom(s => s.User.FirstName))
                .ForMember(d => d.LastName, o => o.MapFrom(s => s.User.LastName))
                .ForMember(d => d.UserObjectId, o => o.MapFrom(s => s.User.Id))
                .ForMember(d => d.UserName, o => o.MapFrom(s => s.User.UserName))
                .ForMember(d => d.TerminalObjectId, o => o.MapFrom(s => s.Terminal.Id))
                .ForMember(d => d.TerminalName, o => o.MapFrom(s => s.Terminal.Name))
                .ForMember(d => d.SourceType, o => o.MapFrom(s => s.TaxSource.ToString()))
                .ForMember(d => d.ObjectId, o => o.MapFrom(s => s.Id))
                .ForMember(d => d.TaxType, o => o.MapFrom(s => s.TaxType.ToString()))
                .ForMember(d => d.LocalCreatedDateTime, o => o.MapFrom(s => s.DateTime.LocalCreatedDateTime))
                .ForMember(d => d.ApplicationId, o => o.MapFrom(s => s.Application.Id))
                .ForMember(d => d.ApplicationName, o => o.MapFrom(s => s.Application.Name))
                .ForMember(d => d.EnterpriseObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Id))
                .ForMember(d => d.EnterpriseName, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Name))
                .ForMember(d => d.SiteObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Id))
                .ForMember(d => d.SiteName, o => o.MapFrom(s => s.RevenueCenter.Site.Name))
                .ForMember(d => d.RevenueCenterObjectId, o => o.MapFrom(s => s.RevenueCenter.Id))
                .ForMember(d => d.RevenueCenterName, o => o.MapFrom(s => s.RevenueCenter.Name))
                .ForMember(d => d.TerminalObjectId, o => o.MapFrom(s => s.Terminal.Id))
                .ForMember(d => d.TerminalName, o => o.MapFrom(s => s.Terminal.Name))
                ;

            base.CreateMap<ReportAccount, Account>()
                .ForMember(d => d.Id, o => o.Ignore())
                .ForMember(d => d.BusinessDate, o => o.MapFrom(s => s.DateTime.BusinessDate))
                .ForMember(d => d.CreatedDateTime, o => o.MapFrom(s => s.DateTime.CreatedDateTime))
                .ForMember(d => d.AccountType, o => o.MapFrom(s => s.AccountType.ToString()))
                .ForMember(d => d.ObjectId, o => o.MapFrom(s => s.Id))
                .ForMember(d => d.LocalCreatedDateTime, o => o.MapFrom(s => s.DateTime.LocalCreatedDateTime))
                .ForMember(d => d.FullName, o => o.MapFrom(s => s.DisplayName))
                .ForMember(d => d.ApplicationId, o => o.MapFrom(s => s.Application.Id))
                .ForMember(d => d.ApplicationName, o => o.MapFrom(s => s.Application.Name))
                .ForMember(d => d.EnterpriseObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Id))
                .ForMember(d => d.EnterpriseName, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Name))
                .ForMember(d => d.SiteObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Id))
                .ForMember(d => d.SiteName, o => o.MapFrom(s => s.RevenueCenter.Site.Name))
                .ForMember(d => d.RevenueCenterObjectId, o => o.MapFrom(s => s.RevenueCenter.Id))
                .ForMember(d => d.RevenueCenterName, o => o.MapFrom(s => s.RevenueCenter.Name))
                .ForMember(d => d.TerminalObjectId, o => o.MapFrom(s => s.Terminal.Id))
                .ForMember(d => d.TerminalName, o => o.MapFrom(s => s.Terminal.Name))
                ;

            base.CreateMap<ReportPayment, Payment>()
                .ForMember(d => d.Id, o => o.Ignore())
                .ForMember(d => d.AuthorizedByFirstName, o => o.MapFrom(s => s.AuthorizedBy == null
                    ? null 
                    : s.AuthorizedBy.FirstName))
                .ForMember(d => d.AuthorizedByLastName, o => o.MapFrom(s => s.AuthorizedBy == null
                    ? null 
                    : s.AuthorizedBy.LastName))
                .ForMember(d => d.AuthorizedByUserName, o => o.MapFrom(s => s.AuthorizedBy == null
                    ? null 
                    : s.AuthorizedBy.UserName))
                .ForMember(d => d.BusinessDate, o => o.MapFrom(s => s.DateTime.BusinessDate))
                .ForMember(d => d.CreatedDateTime, o => o.MapFrom(s => s.DateTime.CreatedDateTime))
                .ForMember(d => d.EnterpriseObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Id))
                .ForMember(d => d.EnterpriseName, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Name))
                .ForMember(d => d.SiteObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Id))
                .ForMember(d => d.SiteName, o => o.MapFrom(s => s.RevenueCenter.Site.Name))
                .ForMember(d => d.RevenueCenterObjectId, o => o.MapFrom(s => s.RevenueCenter.Id))
                .ForMember(d => d.RevenueCenterName, o => o.MapFrom(s => s.RevenueCenter.Name))
                .ForMember(d => d.TerminalObjectId, o => o.MapFrom(s => s.Terminal.Id))
                .ForMember(d => d.TerminalName, o => o.MapFrom(s => s.Terminal.Name))
                .ForMember(d => d.FirstName, o => o.MapFrom(s => s.User.FirstName))
                .ForMember(d => d.LastName, o => o.MapFrom(s => s.User.LastName))
                .ForMember(d => d.UserObjectId, o => o.MapFrom(s => s.User.Id))
                .ForMember(d => d.UserName, o => o.MapFrom(s => s.User.UserName))
                .ForMember(d => d.TimeZone, o => o.MapFrom(s => s.RevenueCenter.Site.TimeZone))
                .ForMember(d => d.TipOwnerFirstName, o => o.MapFrom(s => s.TipOwner.FirstName))
                .ForMember(d => d.TipOwnerLastName, o => o.MapFrom(s => s.TipOwner.LastName))
                .ForMember(d => d.TipOwnerUserObjectId, o => o.MapFrom(s => s.TipOwner.Id))
                .ForMember(d => d.TipOwnerUserName, o => o.MapFrom(s => s.TipOwner.UserName))
                .ForMember(d => d.AmountOwnerFirstName, o => o.MapFrom(s => s.AmountOwner.FirstName))
                .ForMember(d => d.AmountOwnerLastName, o => o.MapFrom(s => s.AmountOwner.LastName))
                .ForMember(d => d.AmountOwnerUserObjectId, o => o.MapFrom(s => s.AmountOwner.Id))
                .ForMember(d => d.AmountOwnerUserName, o => o.MapFrom(s => s.AmountOwner.UserName))
                .ForMember(d => d.ObjectId, o => o.MapFrom(s => s.Id))
                .ForMember(d => d.LocalCreatedDateTime, o => o.MapFrom(s => s.DateTime.LocalCreatedDateTime))
                .ForMember(d => d.PaymentAccount, o => o.MapFrom(s => s.Account))
                .ForMember(d => d.ApplicationId, o => o.MapFrom(s => s.Application.Id))
                .ForMember(d => d.ApplicationName, o => o.MapFrom(s => s.Application.Name))
                .ForMember(d => d.EnterpriseObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Id))
                .ForMember(d => d.EnterpriseName, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Name))
                .ForMember(d => d.SiteObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Id))
                .ForMember(d => d.SiteName, o => o.MapFrom(s => s.RevenueCenter.Site.Name))
                .ForMember(d => d.RevenueCenterObjectId, o => o.MapFrom(s => s.RevenueCenter.Id))
                .ForMember(d => d.RevenueCenterName, o => o.MapFrom(s => s.RevenueCenter.Name))
                .ForMember(d => d.TerminalObjectId, o => o.MapFrom(s => s.Terminal.Id))
                .ForMember(d => d.TerminalName, o => o.MapFrom(s => s.Terminal.Name))
                ;

            base.CreateMap<ReportPaymentResponse, PaymentResponse>()
                .ForMember(d => d.LocalCreatedDateTime, o => o.MapFrom(s => s.DateTime.LocalCreatedDateTime))
                .ForMember(d => d.BusinessDate, o => o.MapFrom(s => s.DateTime.BusinessDate))
                .ForMember(d => d.CreatedDateTime, o => o.MapFrom(s => s.DateTime.CreatedDateTime))
                .ReverseMap();

            base.CreateMap<ReportGiftCardSold, GiftCardSold>()
                .ForMember(d => d.LocalCreatedDateTime, o => o.MapFrom(s => s.DateTime.LocalCreatedDateTime))
                .ForMember(d => d.BusinessDate, o => o.MapFrom(s => s.DateTime.BusinessDate))
                .ForMember(d => d.CreatedDateTime, o => o.MapFrom(s => s.DateTime.CreatedDateTime))
                .ReverseMap();

            base.CreateMap<ReportOrderCustomer, OrderCustomer>()
                .ForMember(d => d.LocalCreatedDateTime, o => o.MapFrom(s => s.DateTime.LocalCreatedDateTime))
                .ForMember(d => d.BusinessDate, o => o.MapFrom(s => s.DateTime.BusinessDate))
                .ForMember(d => d.CreatedDateTime, o => o.MapFrom(s => s.DateTime.CreatedDateTime))
                .ReverseMap();

            base.CreateMap<ReportAccount, PaymentAccount>()
                .ForMember(d => d.BusinessDate, o => o.MapFrom(s => s.DateTime.BusinessDate))
                .ForMember(d => d.CreatedDateTime, o => o.MapFrom(s => s.DateTime.CreatedDateTime))
                .ForMember(d => d.AccountType, o => o.MapFrom(s => s.AccountType.ToString()))
                .ForMember(d => d.ObjectId, o => o.MapFrom(s => s.Id))
                .ForMember(d => d.LocalCreatedDateTime, o => o.MapFrom(s => s.DateTime.LocalCreatedDateTime))
                .ForMember(d => d.ApplicationId, o => o.MapFrom(s => s.Application.Id))
                .ForMember(d => d.ApplicationName, o => o.MapFrom(s => s.Application.Name))
                .ForMember(d => d.EnterpriseObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Id))
                .ForMember(d => d.EnterpriseName, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Name))
                .ForMember(d => d.SiteObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Id))
                .ForMember(d => d.SiteName, o => o.MapFrom(s => s.RevenueCenter.Site.Name))
                .ForMember(d => d.RevenueCenterObjectId, o => o.MapFrom(s => s.RevenueCenter.Id))
                .ForMember(d => d.RevenueCenterName, o => o.MapFrom(s => s.RevenueCenter.Name))
                .ForMember(d => d.TerminalObjectId, o => o.MapFrom(s => s.Terminal.Id))
                .ForMember(d => d.TerminalName, o => o.MapFrom(s => s.Terminal.Name))
                ;

            base.CreateMap<AuditEvent, Event>()
                .ReverseMap();

            base.CreateMap<ConfigurationUser, User>()
                .ForMember(d => d.ApplicationId, o => o.MapFrom(s => s.Application.Id))
                .ForMember(d => d.ApplicationName, o => o.MapFrom(s => s.Application.Name))
                .ForMember(d => d.EnterpriseName, o => o.MapFrom(s => s.Enterprise.Name))
                .ForMember(d => d.EnterpriseObjectId, o => o.MapFrom(s => s.Enterprise.Id))
                .ForMember(d => d.Id, o => o.Ignore())
                .ForMember(d => d.HiredDateTime, o => o.MapFrom(s => s.HiredDateTime.CreatedDateTime))
                .ForMember(d => d.LocalHiredDateTime, o => o.MapFrom(s => s.HiredDateTime.LocalCreatedDateTime))
                .ForMember(d => d.ObjectId, o => o.MapFrom(s => s.Id))
                ;

            base.CreateMap<ConfigurationUserRole, UserRole>()
                .ForMember(d => d.ApplicationId, o => o.MapFrom(s => s.Application.Id))
                .ForMember(d => d.ApplicationName, o => o.MapFrom(s => s.Application.Name))
                .ForMember(d => d.OrganizationName, o => o.MapFrom(s => s.Organization.Name))
                .ForMember(d => d.OrganizationObjectId, o => o.MapFrom(s => s.Organization.Id))
                .ForMember(d => d.OrganizationTier, o => o.MapFrom(s => s.Organization.OrganizationTier.ToString()))
                .ForMember(d => d.Id, o => o.Ignore())
                .ForMember(d => d.ObjectId, o => o.MapFrom(s => s.Id))
                ;

            base.CreateMap<ConfigurationUserRolePermission, UserRolePermission>()
                .ForMember(d => d.ApplicationId, o => o.MapFrom(s => s.Application.Id))
                .ForMember(d => d.ApplicationName, o => o.MapFrom(s => s.Application.Name))
                .ForMember(d => d.OrganizationName, o => o.MapFrom(s => s.Organization.Name))
                .ForMember(d => d.OrganizationObjectId, o => o.MapFrom(s => s.Organization.Id))
                .ForMember(d => d.OrganizationTier, o => o.MapFrom(s => s.Organization.OrganizationTier.ToString()))
                .ForMember(d => d.Id, o => o.Ignore())
                .ForMember(d => d.ObjectId, o => o.MapFrom(s => s.Id))
                ;

            base.CreateMap<StagedTimePunch, TimePunch>()
                .ForMember(d => d.Id, o => o.Ignore())
                .ForMember(d => d.ApplicationId, o => o.MapFrom(s => s.Application.Id))
                .ForMember(d => d.ApplicationName, o => o.MapFrom(s => s.Application.Name))
                .ForMember(d => d.EnterpriseObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Id))
                .ForMember(d => d.EnterpriseName, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Name))
                .ForMember(d => d.SiteObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Id))
                .ForMember(d => d.SiteName, o => o.MapFrom(s => s.RevenueCenter.Site.Name))
                .ForMember(d => d.RevenueCenterObjectId, o => o.MapFrom(s => s.RevenueCenter.Id))
                .ForMember(d => d.RevenueCenterName, o => o.MapFrom(s => s.RevenueCenter.Name))
                .ForMember(d => d.TerminalObjectId, o => o.MapFrom(s => s.Terminal.Id))
                .ForMember(d => d.TerminalName, o => o.MapFrom(s => s.Terminal.Name))
                .ForMember(d => d.LastName, o => o.MapFrom(s => s.User.LastName))
                .ForMember(d => d.FirstName, o => o.MapFrom(s => s.User.FirstName))
                .ForMember(d => d.UserName, o => o.MapFrom(s => s.User.UserName))
                .ForMember(d => d.UserObjectId, o => o.MapFrom(s => s.User.Id))
                .ForMember(d => d.ObjectId, o => o.MapFrom(s => s.Id))
                .ForMember(d => d.BusinessDate, o => o.MapFrom(s => s.CreatedDateTime.BusinessDate))
                .ForMember(d => d.CreatedDateTime, o => o.MapFrom(s => s.CreatedDateTime.CreatedDateTime))
                .ForMember(d => d.LocalCreatedDateTime, o => o.MapFrom(s => s.CreatedDateTime.LocalCreatedDateTime))
                ;

            base.CreateMap<ReportNoSale, NoSale>()
                .ForMember(d => d.Id, o => o.Ignore())
                .ForMember(d => d.ApplicationId, o => o.MapFrom(s => s.Application.Id))
                .ForMember(d => d.ApplicationName, o => o.MapFrom(s => s.Application.Name))
                .ForMember(d => d.EnterpriseObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Id))
                .ForMember(d => d.EnterpriseName, o => o.MapFrom(s => s.RevenueCenter.Site.Enterprise.Name))
                .ForMember(d => d.SiteObjectId, o => o.MapFrom(s => s.RevenueCenter.Site.Id))
                .ForMember(d => d.SiteName, o => o.MapFrom(s => s.RevenueCenter.Site.Name))
                .ForMember(d => d.RevenueCenterObjectId, o => o.MapFrom(s => s.RevenueCenter.Id))
                .ForMember(d => d.RevenueCenterName, o => o.MapFrom(s => s.RevenueCenter.Name))
                .ForMember(d => d.TerminalObjectId, o => o.MapFrom(s => s.Terminal.Id))
                .ForMember(d => d.TerminalName, o => o.MapFrom(s => s.Terminal.Name))
                .ForMember(d => d.LastName, o => o.MapFrom(s => s.User.LastName))
                .ForMember(d => d.FirstName, o => o.MapFrom(s => s.User.FirstName))
                .ForMember(d => d.UserName, o => o.MapFrom(s => s.User.UserName))
                .ForMember(d => d.UserObjectId, o => o.MapFrom(s => s.User.Id))
                .ForMember(d => d.AuthorizedByFirstName, o => o.MapFrom(s => s.AuthorizedBy.FirstName))
                .ForMember(d => d.AuthorizedByLastName, o => o.MapFrom(s => s.AuthorizedBy.LastName))
                .ForMember(d => d.AuthorizedByUserName, o => o.MapFrom(s => s.AuthorizedBy.UserName))
                .ForMember(d => d.AuthorizedByObjectId, o => o.MapFrom(s => s.AuthorizedBy.Id))
                .ForMember(d => d.ObjectId, o => o.MapFrom(s => s.Id))
                .ForMember(d => d.BusinessDate, o => o.MapFrom(s => s.CreatedDateTime.BusinessDate))
                .ForMember(d => d.CreatedDateTime, o => o.MapFrom(s => s.CreatedDateTime.CreatedDateTime))
                .ForMember(d => d.LocalCreatedDateTime, o => o.MapFrom(s => s.CreatedDateTime.LocalCreatedDateTime))
                .ForMember(d => d.ActionType, o => o.MapFrom(s => s.ActionType.ToString()))
                ;
        }
    }
}
