with customers as (
    select * from {{ ref('stg_customers') }}
),

orders as (
    select
        customer_id,
        count(*) as total_orders,
        count(case when status = 'completed' then 1 end) as completed_orders,
        sum(case when status = 'completed' then net_revenue else 0 end) as total_revenue,
        sum(case when status = 'completed' then gross_profit else 0 end) as total_profit,
        min(order_date) as first_order_date,
        max(order_date) as last_order_date,
        avg(case when status = 'completed' then net_revenue end) as avg_order_value
    from {{ ref('int_orders_enriched') }}
    group by 1
),

final as (
    select
        c.customer_id,
        c.full_name,
        c.email,
        c.country,
        c.city,
        c.segment,
        c.signup_date,

        -- Order metrics
        coalesce(o.total_orders, 0) as total_orders,
        coalesce(o.completed_orders, 0) as completed_orders,
        coalesce(o.total_revenue, 0) as lifetime_revenue,
        coalesce(o.total_profit, 0) as lifetime_profit,
        o.first_order_date,
        o.last_order_date,
        coalesce(o.avg_order_value, 0) as avg_order_value,

        -- Customer classification
        case
            when coalesce(o.total_revenue, 0) >= 2000 then 'VIP'
            when coalesce(o.total_revenue, 0) >= 1000 then 'High Value'
            when coalesce(o.total_revenue, 0) >= 500 then 'Medium Value'
            else 'Low Value'
        end as value_tier,

        -- Days since last order
        case
            when o.last_order_date is not null
            then cast(current_date - o.last_order_date as integer)
            else null
        end as days_since_last_order

    from customers c
    left join orders o on c.customer_id = o.customer_id
)

select * from final