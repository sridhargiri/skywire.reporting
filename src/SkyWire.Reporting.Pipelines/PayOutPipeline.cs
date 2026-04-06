using AutoMapper;
using SkyWire.Reporting.DataAccess;
using SkyWire.Reporting.Models;
using SkyWire.Reporting.Transformations;
using System;
using System.Collections.Generic;
using System.Linq;
using System.Text;
using System.Threading.Tasks;

namespace SkyWire.Reporting.Pipelines
{
    public class PayOutPipeline : NoSalePipeline
    {
        public PayOutPipeline(
            IMapper mapper,
            ITransformationFactory transformationFactory,
            IReportRepository<NoSale> noSaleRepository)
            : base(mapper, transformationFactory, noSaleRepository)
        {
        }

        public override string Action => Actions.PAY_OUT;
    }
}
