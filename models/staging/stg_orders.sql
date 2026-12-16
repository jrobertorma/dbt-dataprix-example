with source as (
    select * from {{ ref('raw_orders') }}
),

renamed as (
    select
        order_id,
        customer_id,
        product_id,
        cast(order_date as date) as order_date,
        quantity,
        discount_pct / 100.0 as discount_rate,
        lower(status) as status,
        lower(channel) as channel,
        current_timestamp as _loaded_at
    from source
)

select * from renamed