with orders as (
    select * from {{ ref('stg_orders') }}
),

customers as (
    select * from {{ ref('stg_customers') }}
),

products as (
    select * from {{ ref('stg_products') }}
),

enriched as (
    select
        o.order_id,
        o.order_date,
        date_trunc('month', o.order_date) as order_month,
        date_trunc('quarter', o.order_date) as order_quarter,
        extract(year from o.order_date) as order_year,

        -- Customer info
        o.customer_id,
        c.full_name as customer_name,
        c.segment as customer_segment,
        c.country as customer_country,
        c.city as customer_city,

        -- Product info
        o.product_id,
        p.product_name,
        p.category as product_category,
        p.subcategory as product_subcategory,

        -- Order details
        o.quantity,
        o.discount_rate,
        o.status,
        o.channel,

        -- Financial calculations
        p.price as unit_price,
        p.cost as unit_cost,
        p.price * o.quantity as gross_revenue,
        p.price * o.quantity * (1 - o.discount_rate) as net_revenue,
        p.cost * o.quantity as total_cost,
        p.price * o.quantity * (1 - o.discount_rate) - p.cost * o.quantity as gross_profit,

        -- Margin
        case
            when p.price * o.quantity * (1 - o.discount_rate) > 0
            then round(
                (p.price * o.quantity * (1 - o.discount_rate) - p.cost * o.quantity)
                / (p.price * o.quantity * (1 - o.discount_rate)) * 100, 2
            )
            else 0
        end as margin_pct

    from orders o
    left join customers c on o.customer_id = c.customer_id
    left join products p on o.product_id = p.product_id
)

select * from enriched