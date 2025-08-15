{{ config(materialized='table') }}

with raw_facts as(
    select 
        data:"data"."aqi":: string as aqi,
        data:"data"."dominentpol" :: string  as dominant_pollutant,
        data:"data"."iaqi"."t"."v" :: float as temperature,
        data:"data"."iaqi"."h"."v" :: float as humidity,
        data:"data"."iaqi"."p"."v"  :: float as air_pressure,
        data:"data"."iaqi"."w"."v" :: float as wind_speed,

        -- data for joining
        data:"data"."city"."geo"[0]:: float as latitude,
        data:"data"."city"."geo"[1]:: float as longitude,
        data:"data"."attributions"[0]."name"::string as main_source_name,
        data:"data"."attributions"[1]."name" ::string as sub_source_name,
        data:"data"."iaqi"."co"."v":: float as  co_value,
        data:"data"."iaqi"."no2"."v":: float as  no2_value,
        data:"data"."iaqi"."o3"."v":: float as  o3_value,
        data:"data"."iaqi"."pm10"."v":: float as  pm10_value,
        data:"data"."iaqi"."pm25"."v":: float as  pm25_value,
        data:"data"."iaqi"."so2"."v":: float as  so2_value,
        parse_json(data):"data"."time"."iso"::string as iso_datetime
        
    from {{ source('raw', 'STAGING_DATA') }}
),
dim_city as(
    select * from {{ref('dim_city')}}
),
dim_source as(
    select * from {{ref('dim_source')}}
),
dim_pollutants as(
    select * from {{ref('dim_pollutants')}}
),
dim_datetime as(
    select * from {{ref('dim_datetime')}}
),

final as(
    select 
        row_number() over (order by aqi) as fact_aqi_id,
        rf.aqi ,
        c.city_id,
        d.datetime_id,
        s.source_id,
        p.pollutant_id,
        rf.dominant_pollutant,
        rf.temperature,
        rf.humidity,
        rf.air_pressure,
        rf.wind_speed
    from raw_facts rf
    inner join dim_city c
        on rf.latitude = c.latitude
        and  rf.longitude = c.longitude 
    inner join dim_datetime d
        on d.date = to_date(to_timestamp_tz(rf.iso_datetime))
        and d.time = to_char(to_timestamp_tz(rf.iso_datetime), 'HH24:MI:SS')
    inner join dim_source s 
        on s.main_source_name = rf.main_source_name
        and s.sub_source_name = rf.sub_source_name
    inner join dim_pollutants p 
        on p.co_value = rf.co_value
        and p.no2_value =rf.no2_value
        and p.o3_value =rf.o3_value
        and p.pm10_value=rf.pm10_value
        and p.pm25_value =rf.pm25_value
        and p.so2_value =rf.so2_value    
)
select * from final