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
    public class DrawerReleasedPipeline : NoSalePipeline
    {
        public DrawerReleasedPipeline(
            IMapper mapper, 
            ITransformationFactory transformationFactory, 
            IReportRepository<NoSale> reportRepository) 
            : base(mapper, transformationFactory, reportRepository)
        {
        }

        public override string Action => Actions.RELEASE_DRAWER;
    }
}
