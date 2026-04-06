using AutoMapper;
using SkyWire.Reporting.DataAccess;
using SkyWire.Reporting.Transformations;

namespace SkyWire.Reporting.Pipelines
{
    public class TipPayoutPipeline : TipPipeline
    {
        public TipPayoutPipeline(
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
        public override string Action => Actions.TIP_PAYOUT;
    }
}
