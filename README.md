# End-to-End Retail Analytics Project: CLV & Churn Insights

> **Modern Data Stack (MDS)** prensipleri kullanılarak e-ticaret verilerinden iş odaklı metrikler üreten uçtan uca veri ambarı (Data Warehouse) ve analitik pipeline projesi.

## Kullanılan Teknolojiler & Mimari
- **Data Warehouse:** Google BigQuery (Bulut tabanlı veri ambarı çözümü)
- **Data Transformation:** dbt Core (v1.11.11)
- **Business Intelligence (BI):** Google Looker Studio
- **Version Control:** Git & GitHub

## Veri Ambarı Katman Yapısı (Data Lineage)
Veri dönüşüm süreçleri dbt felsefesine uygun olarak katmanlı bir yapıda kurgulanmıştır:
1. **Staging (`stg_online_retail`):** Ham e-ticaret verilerinin veri tipleri optimize edilmiş, fatura bazlı iade/iptal durumları (`InvoiceNo` içerisindeki 'C' prefix'i) boolean formatına çevrilerek temizlenmiştir.
2. **Marts - Facts (`fct_orders`):** Fatura seviyesinde sipariş hacmi, net/brüt ciro analizi ve operasyonel iptal durumlarını tutan olgu tablosu.
3. **Marts - Dimensions (`dim_customers`):** Müşteri bazında toplam harcama (CLV), ilk/son alışveriş tarihleri, **Recency** takibi ve kurumsal kurallara uygun dinamik müşteri segmentasyonu içeren boyut tablosu.

## Veri Kalitesi & Test Süreçleri (Data Quality)
- Projede veri bütünlüğünü ve kalitesini garanti altına almak için `unique`, `not_null` ve `accepted_values` şema testleri kurgulanmıştır.
- Özellikle `dim_customers` tablosundaki müşteri çoklamaları ve ülke bazlı mükerrer kayıtlar, **SQL Pencere Fonksiyonları (`ROW_NUMBER() OVER (...)`)** kullanılarak mimari seviyede çözülmüştür.

## Raporlama ve Dashboard Çıktıları (Looker Studio)
Projenin son çıktısı olarak iki sayfalık dinamik bir **Yönetici ve Operasyon Raporu** tasarlanmıştır:
- **Sayfa 1 (Müşteri Analitiği):** VIP, High, Medium, Low Value müşteri segmentasyonu dağılımları ve 90 günlük Churn risk analizi.
- **Sayfa 2 (Satış & Operasyon):** Zaman serisi çizgi grafiği ile ciro trendleri (`Revenue Trend`), Sipariş Karşılama ve İade Oranları (`Order Fulfillment Rate`) ve en çok satan ürünlerin analizi.
