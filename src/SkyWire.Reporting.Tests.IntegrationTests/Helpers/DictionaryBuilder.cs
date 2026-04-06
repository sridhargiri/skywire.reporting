using SkyWire.Reporting.Models;
using System;
using System.Collections.Generic;
using System.Linq.Expressions;
using System.Text;

namespace SkyWire.Reporting.Tests.IntegrationTests.Helpers
{
    public class DictionaryBuilder
    {
        public PropertyIncluder<T> CreateFrom<T>(T model)
        {
            return new PropertyIncluder<T>(model);
        }

        public class PropertyIncluder<T>
        {
            private IDictionary<string, object> _modelDictionary;

            private T _model;

            public PropertyIncluder(T model)
            {
                _modelDictionary = new Dictionary<string, object>();

                _model = model;
            }

            public PropertyIncluder<T> Include<TProperty>(Expression<Func<T, TProperty>> propertySelector)
            {
                var propertyValue = propertySelector.Compile().Invoke(_model);
                var propertyName = ((MemberExpression)propertySelector.Body).Member.Name;

                _modelDictionary.Add(propertyName, propertyValue);

                return this;
            }

            public PropertyIncluder<T> IncludeAs<TProperty>(Expression<Func<T, TProperty>> propertySelector, Func<T, object> valueSelector)
            {
                var propertyValue = valueSelector.Invoke(_model);
                var propertyName = ((MemberExpression)propertySelector.Body).Member.Name;

                _modelDictionary.Add(propertyName, propertyValue);

                return this;
            }

            public IDictionary<string, object> Build() => 
                _modelDictionary;
        }
    }
}
