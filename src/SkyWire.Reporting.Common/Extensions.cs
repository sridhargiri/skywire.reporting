using Newtonsoft.Json;
using Newtonsoft.Json.Converters;
using System;
using System.Collections.Generic;
using System.ComponentModel;
using System.Configuration;
using System.Linq;
using System.Text;

namespace SkyWire.Reporting.Common
{
    /// <summary>
    /// Represents common helper methods.
    /// </summary>
    public static class Extensions
    {
        /// <summary>
        /// Deserializes a JSON string into the given object.
        /// </summary>
        /// <typeparam name="TSource">The type of object to deserialize into.</typeparam>
        /// <param name="json">The JSON to deserialize from.</param>
        /// <returns>The deserialized object.</returns>
        public static TSource FromJson<TSource>(this string json) =>
            JsonConvert.DeserializeObject<TSource>(json, new JsonSerializerSettings
            {
                DateParseHandling = DateParseHandling.DateTimeOffset,
                //Converters = new List<JsonConverter>
                //{
                //    new DateTimeIgnoreTimezoneConverter(),
                //},
            });

        /// <summary>
        /// Serializes an object into a JSON string. 
        /// </summary>
        /// <typeparam name="TSource">The type of object to serialize from.</typeparam>
        /// <param name="source">The object to serialize from.</param>
        /// <returns>The JSON formatted string string.</returns>
        public static string ToJson<TSource>(this TSource source) =>
            JsonConvert.SerializeObject(source);

        /// <summary>
        /// Converts the string to the given type.
        /// </summary>
        /// <typeparam name="TSource">The type to convert to.</typeparam>
        /// <param name="source">The string to convert from.</param>
        /// <returns>The converted value of the string.</returns>
        public static TSource ConvertTo<TSource>(this string source) =>
            (TSource)TypeDescriptor
                .GetConverter(typeof(TSource))
                .ConvertFromString(source);

        public static IEnumerable<TSource> DistinctBy<TSource, TKey>(this IEnumerable<TSource> source, Func<TSource, TKey> selector)
        {
            var hashSet = new HashSet<TKey>();

            foreach (var element in source)
                if (hashSet.Add(selector(element)))
                    yield return element;
        }

        public static byte[] ToUTF8(this string source) =>
            Encoding.UTF8.GetBytes(source);

        public static string FromUTF8(this byte[] source) =>
            Encoding.UTF8.GetString(source);

        public static StringBuilder AppendWhen(this StringBuilder stringBuilder, string value, Func<bool> predicate)
        {
            if (predicate())
                stringBuilder.Append(value);

            return stringBuilder;
        }

        public static StringBuilder AppendLineWhen(this StringBuilder stringBuilder, string text, Func<bool> predicate)
        {
            if (predicate())
                stringBuilder.AppendLine(text);

            return stringBuilder;
        }

        /// <summary>
        /// The purpose of this converter is to ensure that the original local time is preserved.
        /// Ordinarily date times are deserialized using the current machine's time zone, which means
        /// that if a DateTime was serialized in EST and deserialized in PST then the time would be
        /// converted to PST. By ignoring timezone, this converter ensures that the original EST local 
        /// time is preserved.
        /// UTC time will remain unchanged so only local time is affected.
        /// 
        /// See https://learn.microsoft.com/en-us/dotnet/api/system.datetimeoffset?view=net-7.0 for more 
        /// info on why DateTimeOffset enables this.
        /// </summary>
        private class DateTimeIgnoreTimezoneConverter : DateTimeConverterBase
        {
            public override bool CanWrite => false;

            public override object ReadJson(JsonReader reader, Type objectType, object existingValue, JsonSerializer serializer)
            {
                if (reader.Value == null)
                    return null;

                var isoConverter = new IsoDateTimeConverter();

                // Deserialise into a DateTimeOffset which will hold the time and the timezone from the JSON
                var dateTimeOffset = (DateTimeOffset)isoConverter.ReadJson(reader, typeof(DateTimeOffset), existingValue, serializer);

                // Return the original datetime without timezone information
                return dateTimeOffset.DateTime;
            }

            // This converter should only be used for deserialisation so this method is not required
            public override void WriteJson(JsonWriter writer, object value, JsonSerializer serializer)
            {
                throw new NotImplementedException();
            }
        }
    }
}
