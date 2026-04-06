using AutoMapper;
using SkyWire.Reporting.DataAccess;
using SkyWire.Reporting.Transformations;

namespace SkyWire.Reporting.Pipelines
{
    public class TipCancelPipeline : TipPipeline
    {
        public TipCancelPipeline(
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
        public override string Action => Actions.TIP_CANCEL;
    }
}
