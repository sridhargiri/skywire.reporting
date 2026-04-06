using System;
using System.Collections.Generic;
using System.Collections.ObjectModel;

namespace SkyWire.Reporting.Pipelines.Pos.Models
{
    public class Plugin
    {
        public Guid Id { get; set; }
        public string Name { get; set; }
        public string Description { get; set; }
        public PluginType PluginType { get; set; }
    }
}
