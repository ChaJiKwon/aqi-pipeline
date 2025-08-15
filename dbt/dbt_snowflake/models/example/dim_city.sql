{{ config(materialized='table') }}

with dim_city_raw as(
    select distinct
        data:"data"."city"."geo"[0]:: float as latitude,
        data:"data"."city"."geo"[1]:: float as longitude,
        data:"data"."city"."name":: string as  station_name,
    from {{ source('raw', 'STAGING_DATA') }}      
),
dim_city as (
    select 
        row_number() over (order by station_name) as city_id,  
        latitude,
        longitude,
        station_name
    from dim_city_raw
)
select * from dim_city