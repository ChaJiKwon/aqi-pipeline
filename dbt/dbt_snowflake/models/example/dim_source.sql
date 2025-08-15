{{ config(materialized='table') }}

with source_raw as(
    select distinct 
        data:"data"."attributions"[0]."name"::string as main_source_name,
        data:"data"."attributions"[0]."url" ::string as main_source_url,
        data:"data"."attributions"[1]."name" ::string as sub_source_name,
        data:"data"."attributions"[1]."url" ::string as sub_source_url
    from {{ source('raw', 'STAGING_DATA') }}      
),
dim_sources as(
    select 
        row_number() over (order by main_source_name) as source_id,  
        main_source_name,
        main_source_url,
        sub_source_name,
        sub_source_url
    from source_raw
)
select * from dim_sources