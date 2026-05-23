with staging_data as (
    select * from {{ ref('stg_online_retail') }}
),

invoice_summary as (
    select
        invoice_no,
        customer_id,
        country,
        min(invoice_date) as invoice_date,

        -- Tüm satırların mutlak değerini değil, gerçek net tutarını alalım
        sum(total_amount) as order_value,
        sum(quantity) as total_items,

        -- Eğer herhangi bir satır iptal edildiyse faturayı iptal işaretle
        max(case when is_cancelled = true then 1 else 0 end) as has_cancellation

    from staging_data
    group by 1, 2, 3
)

select
    invoice_no,
    customer_id,
    country,
    invoice_date,
    -- İadelerin tutarı eksi (-) gelecektir, raporlama için mutlak değer (ABS) alabiliriz
    -- veya net ciroyu görmek için olduğu gibi bırakabiliriz. Pozitif göstermek BI tarafında daha kolaydır:
    abs(order_value) as order_value,
    abs(total_items) as total_items,
    case when has_cancellation = 1 then true else false end as is_cancelled
from invoice_summary
-- Sadece içinde gerçek işlem dönen (0 olmayan) faturaları alalım
where order_value != 0
