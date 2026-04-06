using AutoMapper;
using SkyWire.Reporting.Pipelines.Pos.Models;
using System.Linq;

namespace SkyWire.Reporting.Pipelines.Pos.Mappings
{
    public class TimePunchProfile : Profile
    {
        public TimePunchProfile()
        {
            base.CreateMap<TimePunchEvent, StagedTimePunch>()
                .ForMember(d => d.Application, o => o.MapFrom(s =>
                    new ConfigurationApplication
                    {
                        Id = PosConstants.APPLICATION_ID,
                        Name = PosConstants.APPLICATION_NAME,
                    }))
                .ForMember(d => d.CreatedDateTime, o => o.MapFrom(s =>
                    new ReportDateTime
                    {
                        BusinessDate = s.ClockedIn.GetBusinessDate(s.ProfitCenter.BusinessDayStartTime),
                        CreatedDateTime = s.UtcClockedIn,
                        LocalCreatedDateTime = s.ClockedIn,
                    }))
                .ForMember(d => d.RevenueCenter, o => o.MapFrom(s =>
                    new ConfigurationRevenueCenter
                    {
                        Id = s.ProfitCenter.Id.ToString(),
                        Name = s.ProfitCenter.Name,
                        Site = new ConfigurationSite
                        {
                            Id = s.Property.Id.ToString(),
                            Name = s.Property.Name,
                            TimeZone = s.Property.TimeZone,
                            Enterprise = new ConfigurationEnterprise
                            {
                                Id = s.Enterprise.Id.ToString(),
                                Name = s.Enterprise.Name,
                            },
                        },
                    }))
                .ForMember(d => d.Role, o => o.MapFrom(s => s.RoleName))
                .ForMember(d => d.User, o => o.MapFrom(s => 
                    new ConfigurationUser
                    {
                        Id = s.User.Id.ToString(),
                        FirstName = s.User.FirstName,
                        LastName = s.User.LastName,
                        UserName = s.User.UserName,
                    }))
                .ForMember(d => d.Terminal, o => o.MapFrom(s => 
                    new ConfigurationTerminal
                    {
                        Id = s.Terminal.Id.ToString(),
                        Name = s.Terminal.Name,
                    }))
                ;
        }
    }
}
