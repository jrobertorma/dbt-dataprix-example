with source as (
    select * from {{ ref('raw_customers') }}
),

renamed as (
    select
        customer_id,
        first_name,
        last_name,
        first_name || ' ' || last_name as full_name,
        lower(email) as email,
        country,
        city,
        cast(signup_date as date) as signup_date,
        upper(segment) as segment,
        current_timestamp as _loaded_at
    from source
)

select * from renamed