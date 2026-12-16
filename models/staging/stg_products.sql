with source as (
    select * from {{ ref('raw_products') }}
),

renamed as (
    select
        product_id,
        product_name,
        category,
        subcategory,
        price,
        cost,
        price - cost as gross_margin,
        round((price - cost) / price * 100, 2) as margin_pct,
        supplier,
        current_timestamp as _loaded_at
    from source
)

select * from renamed