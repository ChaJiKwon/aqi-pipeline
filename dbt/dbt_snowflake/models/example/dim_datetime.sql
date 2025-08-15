{{ config(materialized='table') }}

with raw_date as (
    select distinct
        parse_json(data):"data"."time"."iso"::string as iso_datetime
    from {{ source('raw', 'STAGING_DATA') }}
),

formatted as (
    select
        iso_datetime,
        -- Chuyển đổi ISO string thành TIMESTAMP với timezone
        to_timestamp_tz(iso_datetime) as ts
    from raw_date
)

select
    row_number() over (order by iso_datetime) as datetime_id,

    -- Lấy ngày (yyyy-mm-dd)
    to_date(ts) as date,
    
    -- Lấy thời gian (hh:mm:ss)
    to_char(ts, 'HH24:MI:SS') as time

from formatted
