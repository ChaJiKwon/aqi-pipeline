{{ config(materialized='table') }}

with raw_pol as(
    select distinct
        data:"data"."iaqi"."co"."v":: float as  co_value,
        data:"data"."iaqi"."no2"."v":: float as  no2_value,
        data:"data"."iaqi"."o3"."v":: float as  o3_value,
        data:"data"."iaqi"."pm10"."v":: float as  pm10_value,
        data:"data"."iaqi"."pm25"."v":: float as  pm25_value,
        data:"data"."iaqi"."so2"."v":: float as  so2_value
    from {{ source('raw', 'STAGING_DATA') }}  
),
dim_pollutants as(
    select
        row_number() over (order by co_value) as pollutant_id,
        co_value,
        no2_value,
        o3_value,
        pm10_value,
        pm25_value,
        so2_value  
    from raw_pol
)

select * from dim_pollutants