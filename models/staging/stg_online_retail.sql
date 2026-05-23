with raw_data as (
    select * from {{ source('source_retail', 'online_retail_data') }}
),

cleaned_data as (
    select
        -- 1. Benzersiz bir satır ID'si (Surrogate Key) oluşturalım
        generate_uuid() as row_id,

        -- 2. Kolon isimlerini ve veri tiplerini standartlaştıralım
        cast(InvoiceNo as string) as invoice_no,
        cast(StockCode as string) as stock_code,
        cast(Description as string) as description,
        cast(Quantity as int64) as quantity,

        -- BigQuery için güvenli timestamp/datetime dönüşümü
        cast(InvoiceDate as timestamp) as invoice_date,
        cast(UnitPrice as float64) as unit_price,
        cast(CustomerID as string) as customer_id,
        cast(Country as string) as country,

        -- 3. İş mantığına hazırlık için hesaplanmış alanlar ekleyelim
        cast(Quantity as int64) * cast(UnitPrice as float64) as total_amount,

        -- Eğer InvoiceNo 'C' ile başlıyorsa bu bir iptal/iadedir
        case
            when starts_with(cast(InvoiceNo as string), 'C') then true
            else false
        end as is_cancelled

    from raw_data
    -- Veri temizleme: Müşteri ID'si olmayan veya hatalı olan satırları filtreleyebiliriz
    -- Ancak kurumsal mimaride analitik için müşteri ID'si boş olanları da takip etmek isteyebiliriz.
    -- Şimdilik CLV ve Churn hesaplayacağımız için customer_id alanı null OLMAYANLARI alıyoruz.
    where CustomerID is not null
)

select * from cleaned_data
