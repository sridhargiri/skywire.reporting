using AutoMapper;
using SkyWire.Reporting.DataAccess;
using SkyWire.Reporting.Transformations;

namespace SkyWire.Reporting.Pipelines
{
    public class TipClockoutPipeLine : TipPipeline
    {

        public TipClockoutPipeLine(
            IConfigurationRepository configurationRepository,
            IReportTipRepository tipRepository,
            IMapper mapper,
            ITransformationFactory transformationFactory)
            : base(
                configurationRepository,
                tipRepository,
                mapper,
                transformationFactory)
        {
        }
        public override string Action => Actions.TIP_CLOCKOUT;
    }
}
