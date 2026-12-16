with enriched_orders as (
    select * from {{ ref('int_orders_enriched') }}
),

final as (
    select
        order_id,
        order_date,
        order_month,
        order_quarter,
        order_year,

        customer_id,
        customer_name,
        customer_segment,
        customer_country,

        product_id,
        product_name,
        product_category,

        quantity,
        discount_rate,
        status,
        channel,

        unit_price,
        unit_cost,
        gross_revenue,
        net_revenue,
        total_cost,
        gross_profit,
        margin_pct,

        -- Flags
        case when status = 'completed' then true else false end as is_completed,
        case when discount_rate > 0 then true else false end as has_discount,
        case when channel = 'online' then true else false end as is_online

    from enriched_orders
)

select * from final