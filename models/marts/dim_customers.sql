with orders as (
    select * from {{ ref('fct_orders') }}
),

-- 1. Her müşterinin en son hangi ülkeden alışveriş yaptığını bulalım (Ülke çoklamasını önlemek için)
customer_country as (
    select
        customer_id,
        country,
        row_number() over (partition by customer_id order by invoice_date desc) as rn
    from orders
),

latest_country as (
    select
        customer_id,
        country
    from customer_country
    where rn = 1
),

-- 2. Metrikleri hesaplayalım
customer_metrics as (
    select
        customer_id,
        min(invoice_date) as first_purchase_date,
        max(invoice_date) as last_purchase_date,
        count(distinct invoice_no) as total_orders,
        sum(order_value) as customer_lifetime_value -- CLV

    from orders
    group by 1
),

-- 3. Ülke ve Metrikleri birleştirelim
joined_data as (
    select
        m.*,
        c.country
    from customer_metrics m
    left join latest_country c on m.customer_id = c.customer_id
),

recency_and_churn as (
    select
        *,
        date_diff(
            date((select max(invoice_date) from orders)),
            date(last_purchase_date),
            day
        ) as days_since_last_purchase
    from joined_data
)

select
    customer_id,
    country,
    first_purchase_date,
    last_purchase_date,
    total_orders,
    customer_lifetime_value,
    days_since_last_purchase,

    -- Business Logic: 90 gündür gelmiyorsa Churn kabul et
    case
        when days_since_last_purchase >= 90 then true
        else false
    end as is_churned,

    -- Müşteri Segmentasyonu
    case
        when customer_lifetime_value >= 5000 then 'VIP Customer'
        when customer_lifetime_value >= 1500 then 'High Value'
        when customer_lifetime_value >= 500 then 'Medium Value'
        else 'Low Value'
    end as customer_segment

from recency_and_churn
