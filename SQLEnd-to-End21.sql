-----SQL END-to-End Proje 2 

DROP TABLE IF EXISTS olist_customers_dataset 

DROP TABLE IF EXISTS olist_order_items_dataset 

DROP TABLE IF EXISTS olist_orders_dataset

DROP TABLE IF EXISTS olist_products_dataset
-----------------------------------------------

SELECT *FROM olist_customers_dataset 

SELECT *
FROM olist_customers_dataset ocd
WHERE ocd.customer_zip_code_prefix::TEXT !~ '^[0-9]+$'; -- Sayısal olmayanları kontrol edin


ALTER TABLE olist_customers_dataset -- Sayısal sütunu int. çevirme 
ALTER COLUMN customer_zip_code_prefix TYPE INT USING (customer_zip_code_prefix::integer);

---------------------------------------------

SELECT *FROM olist_order_items_dataset ooid  

ALTER TABLE olist_order_items_dataset   -- Sayısal sütunu int. çevirme 
ALTER COLUMN order_item_id TYPE INT USING (order_item_id::integer);

ALTER TABLE olist_order_items_dataset   
ALTER COLUMN price TYPE REAL USING (price::real);


ALTER TABLE olist_order_items_dataset
ALTER COLUMN freight_value TYPE REAL
USING freight_value::REAL;

-----------------------------
SELECT *FROM olist_products_dataset opd 

SELECT *
FROM olist_products_dataset opd 
WHERE opd.product_name_lenght !~ '^[0-9]+$';

UPDATE olist_products_dataset 
SET product_name_lenght = NULL
WHERE TRIM(product_name_lenght ) = '';

ALTER TABLE olist_products_dataset -- Sayısal sütunu int. çevirme 
ALTER COLUMN product_name_lenght TYPE INT USING (product_name_lenght::integer);
-----

UPDATE olist_products_dataset 
SET product_description_lenght = NULL
WHERE TRIM(product_description_lenght) = '';

ALTER TABLE olist_products_dataset -- Sayısal sütunu int. çevirme 
ALTER COLUMN product_description_lenght TYPE INT USING (product_description_lenght::integer);
-----

UPDATE olist_products_dataset 
SET product_photos_qty = NULL
WHERE TRIM(product_photos_qty) = '';

ALTER TABLE olist_products_dataset -- Sayısal sütunu int. çevirme 
ALTER COLUMN product_photos_qty TYPE INT USING (product_photos_qty::integer);

-----

UPDATE olist_products_dataset 
SET product_weight_g = NULL
WHERE TRIM(product_weight_g ) = '';

ALTER TABLE olist_products_dataset -- Sayısal sütunu int. çevirme 
ALTER COLUMN product_weight_g  TYPE INT USING (product_weight_g ::integer);
-------
UPDATE olist_products_dataset 
SET product_length_cm = NULL
WHERE TRIM(product_length_cm) = '';

ALTER TABLE olist_products_dataset -- Sayısal sütunu int. çevirme 
ALTER COLUMN product_length_cm TYPE INT USING (product_length_cm::integer);
---------------

UPDATE olist_products_dataset 
SET product_height_cm = NULL
WHERE TRIM(product_height_cm ) = '';

ALTER TABLE olist_products_dataset -- Sayısal sütunu int. çevirme 
ALTER COLUMN product_height_cm  TYPE INT USING (product_height_cm ::integer);


UPDATE olist_products_dataset 
SET product_width_cm = NULL
WHERE TRIM(product_width_cm) = '';

ALTER TABLE olist_products_dataset -- Sayısal sütunu int. çevirme 
ALTER COLUMN product_width_cm TYPE INT USING (product_width_cm::integer);


----------------------------

/*1.Soru:Olist’in aylık toplam gelirini hesaplayın.
 * Çözüm için Öneri: 
 * Sadece teslim edilen siparişleri (order_status = 'delivered') kullanın. 
 * Geliri price + freight_value ile hesaplayın ve order_purchase_timestamp’ı ay-yıl bazında gruplandırın 
 * (DATE_TRUNC('month', ...)). orders ve order_items’ı order_id ile birleştirin. 
*/

SELECT * FROM olist_orders_dataset ood 

SELECT * FROM olist_order_items_dataset ooid 

SELECT 
	DATE_TRUNC('month', ood.order_purchase_timestamp::timestamp) AS order_month,
	SUM(ooid.price + ooid.freight_value) AS total_revenu --- toplam gelir 
FROM olist_orders_dataset ood 
JOIN olist_order_items_dataset ooid  -- iki tablo arasında order_id ile ilişki kuruldu 
	ON ood.order_id = ooid.order_id 
WHERE order_status ='delivered' 
GROUP BY DATE_TRUNC('month', ood.order_purchase_timestamp::timestamp) 
ORDER BY order_month;

/* order_status = 'delivered' -> siparişin teslimi order tablosundan alınacaktır 
 * price -> fiyat  order_items tablosundan alınacaktır 
 * order_id -> JOIN  komutu ile orders ve order_items  tablosunda ortak noktadır iki tablo arasında ilişki kuruldu 
 * Soruda Sadece teslim edilen siparişleri (order_status = 'delivered') kullanın dediği için WHERE komutu ile data gruplandırılır, filitrelenir .
 * Where ile gruplandırılan datanın içinden ay bazında aylık gelir gruplaması GROUP BY  ile yapıldı
 * order_purchase_timestamp’ı ay bazında gruplandırıldı 
 * DATE_TRUNC data tipi timestamp olduğu için düzeltildi
 * DATE_TRUNC('month', ood.order_purchase_timestamp::timestamp) ay bazında tarih kırılımı yapıldı .
 * ORDER BY ile ay bazında sıralama yapıldı 
 */


----------------------

/* 2.Soru:  
En çok satılan 10 ürün kategorisini bulun.  
Çözüm için Öneri: 
Sipariş sayısını (order_item_id) ve toplam satış değerini (price * order_item_id) hesaplayın. 
order_items, products ve orders’ı order_id ve product_id ile birleştirin.
Sadece teslim edilen siparişleri (order_status = 'delivered') kullanın.
product_category_name ile gruplandırın ve sipariş sayısına göre sıralayın. */

SELECT * FROM olist_orders_dataset ood 

SELECT * FROM olist_products_dataset opd 

SELECT * FROM olist_order_items_dataset ooid 

SELECT 
	opd.product_category_name,
	COUNT(ooid.order_item_id ) AS total_orders,
	ROUND(SUM (ooid.price  * ooid.order_item_id)::NUMERIC,2) AS total_revenue -- virgülden sonra 2rakam gel 
FROM olist_order_items_dataset ooid  
JOIN olist_products_dataset opd 
	ON ooid.product_id =opd.product_id 
JOIN olist_orders_dataset ood
	ON ooid.order_id = ood.order_id 
WHERE ood.order_status ='delivered'
GROUP BY opd.product_category_name 
ORDER BY total_orders DESC 
LIMIT 10

ROUND(SUM(ooid.price * ooid.order_item_id)::numeric, 2) AS total_revenue
/* product_category_name-> kategori isimleri product tablosundan alınacaktır 
 * order_status -> siparişin teslimi order tablosundan alınacaktır. 
 * price -> fiyat order_items tablosundan alınacaktır 
 * product_id -> JOIN  komutu ile order_items ve products tablosunda ortak noktadır iki tablo arasında ilişki kuruldu 
 * order_id  -> JOIN  komutu ile orders ve order_items  tablosunda ortak noktadır iki tablo arasında ilişki kuruldu 
 * Soruda Sadece teslim edilen siparişleri (order_status = 'delivered') kullanın dediği için WHERE komutu ile data gruplandırılır, filitrelenir .
 * Where ile gruplandırılan datanın için de product_category_name ile gruplandırma istendiği için GROUP BY kullanılır.  
 * COUNT(ooid.order_item_id ) gruplanmış datadaki toplam sipariş sayısı 
 * SUM (ooid.price ) gruplanmış datadaki toplam gelir 
 * ORDER BY total_orders DESC toplam sipariş sayısını çoktan aza doğru  sıraladı 
 * en çok satılan 10 ürünü istediği için LIMIT 10 olarak sınır verildi 
 */

-------------------------------------------------------------


/*3.Soru:  
Müşterileri toplam harcamalarına göre segmentlere ayırın (>1000 BRL = Premium, 500-1000 BRL = Regular, <500 BRL = Low). 
Çözüm için Öneri: 
Harcamayı price + freight_value ile hesaplayın.
customers, orders ve order_items’ı customer_id ve order_id ile birleştirin.
customer_unique_id ve customer_state ile gruplandırın. 
Sadece teslim edilen siparişleri (order_status = 'delivered') kullanın.  */

SELECT * FROM olist_customers_dataset ocd 

SELECT * FROM olist_orders_dataset ood 

SELECT * FROM olist_order_items_dataset ooid 

SELECT 
	ocd.customer_unique_id ,
	ocd.customer_state ,
	SUM (ooid.price + ooid.freight_value )AS total_segment,
	CASE
		WHEN SUM (ooid.price + ooid.freight_value )>1000 THEN 'Premium'
		WHEN SUM (ooid.price + ooid.freight_value ) BETWEEN 500 AND 1000 THEN 'Regular'
		ELSE 'LOW'
	END	AS BRL
FROM olist_customers_dataset ocd 
JOIN olist_orders_dataset ood 
	ON ocd.customer_id = ood.customer_id 
JOIN olist_order_items_dataset ooid 
	ON ood.order_id = ooid.order_id 
WHERE ood.order_status ='delivered'
GROUP BY ocd.customer_unique_id ,ocd.customer_state 
ORDER BY total_segment DESC;


/* customer_unique_id -> müşteri sayısı ,customer_state  customers tablosundan alınacaktır 
 * order_status -> siparişin teslimi order tablosundan alınacaktır. 
 * price -> fiyat order_items tablosundan alınacaktır 
 * customer_id -> JOIN  komutu ile customers ve orders tablosunda ortak noktadır iki tablo arasında ilişki kuruldu  
 * order_id  - > JOIN  komutu ile order ve order_items tablosunda ortak noktadır iki tablo arasında ilişki kuruldu 
 * Sadece teslim edilen siparişleri (order_status = 'delivered') dediği için datada WHERE komutu ile gruplama yapılır, filitrelenir 
 * customer_unique_id ve customer_state ile gruplandırın dediği için Were komutu ile gruplanan veri içinde GROUP BY komutu ile tekrar grup yapılır. 
 * total_segment -> soruda buna göre sıralam istiyor ORDER BY komutu ile sıralama yapılır 
 * CASE
		WHEN SUM (ooid.price + ooid.freight_value )>1000 THEN 'Premium'
		WHEN SUM (ooid.price + ooid.freight_value ) BETWEEN 500 AND 1000 THEN 'Regular'
		ELSE 'LOW'
	END ile her müşterinin toplam harcamasını hesaplıyor ve bu harcamaya göre etiket verir 
 */ 

----------------------------------------

----------------------------------------

/*4.Soru:  
Her ürün kategorisi için ortalama sipariş değerini (AOV) hesaplayın.  
Çözüm için Öneri:  
price + freight_value ile ortalama sipariş değerini hesaplayın. 
order_items, orders ve products’ı order_id ve product_id ile birleştirin.
Sadece teslim edilen siparişleri (order_status = 'delivered') kullanın.
product_category_name ile gruplandırın. */

SELECT * FROM olist_products_dataset opd 

SELECT *FROM olist_orders_dataset ood 

SELECT * FROM olist_order_items_dataset ooid 

SELECT 
	opd.product_category_name,
	AVG(ooid.price + ooid.freight_value ) AS avg_orders_value
FROM olist_products_dataset opd 
JOIN olist_order_items_dataset ooid  
	ON opd.product_id  = ooid.product_id 
JOIN olist_orders_dataset ood 
	ON ooid.order_id = ood.order_id 
WHERE ood.order_status = 'delivered'
GROUP BY opd.product_category_name 
ORDER BY avg_orders_value DESC;

/* product_category_name-> kategori ismi product tablosundan alınacak 
 * price -> fiyat order_items tablosundan alınacak 
 * order_status = 'delivered' -> order tablosundan alınacak 
 * Her ürün kategorisi için hesaplama yapılacağında products tablosu üzerinden joın yapılacaktır.
 * product_id->JOIN  komutu ile products ve order_items tablosunda ortak noktadır iki tablo arasında ilişki kuruldu 
 * order_id->JOIN  komutu ile order_items  ve orders tablosunda ortak noktadır iki tablo arasında ilişki kuruldu 
 * Sadece teslim edilen siparişleri (order_status = 'delivered') dediği için datada WHERE komutu ile gruplama yapılır  filitrelenir 
 * her ürün kategorisi için deiğinden GROUP BY ile gruplandırma yapılır 
 * */

-------------------------------------------
/*5.Soru:  
Tekrar alım yapan müşterilerin sayısını ve toplam satışlara katkısını (%) hesaplayın.  
Çözüm için Öneri:  
customer_unique_id ile sipariş sayısını (COUNT(DISTINCT order_id)) sayın.
price + freight_value ile toplam harcamayı hesaplayın. 
customers, orders ve order_items’ı customer_id ve order_id ile birleştirin. 
Sadece teslim edilen siparişleri kullanın. 
CTE ile tekrar alımları analiz edin.  */

SELECT * FROM olist_customers_dataset ocd 

SELECT * FROM olist_order_items_dataset ooid 

SELECT * FROM olist_orders_dataset ood 

WITH customer_orders AS (  -- geçiçi tablo 
	SELECT -- müşteri sayısına göre toplam harcama bulundu 
		ocd.customer_unique_id,
		COUNT(DISTINCT ood.order_id) AS order_count,
		SUM(ooid.price + ooid.freight_value) AS total_spend
	FROM olist_customers_dataset ocd
	JOIN olist_orders_dataset ood
		ON ocd.customer_id = ood.customer_id
	JOIN olist_order_items_dataset ooid
		ON ood.order_id = ooid.order_id
	WHERE ood.order_status = 'delivered'
	GROUP BY ocd.customer_unique_id
),
repeat_customer AS ( -- geçici tabloda tekrar eden müşteriler
	SELECT *
	FROM customer_orders
	WHERE order_count > 1
),
total_sales AS ( --geçici tabloda  toplam satışa bakıldı 
	SELECT SUM(total_spend) AS overall_sales --Toplam satış
	FROM customer_orders
)
SELECT
	COUNT(*) AS repeat_customer_count, -- gecici tabloda tekrar alım yapan müşteri sayısı 
	SUM(rc.total_spend) AS repeat_customer_revenue, ---gecici tabloda müşterilerin toplam harcaması
	MAX(ts.overall_sales) AS overall_sales, --gecici tabloda toplam satış değerini yani sistemdeki toplam gelir (overall total revenue) bulundu
	ROUND(  --Tekrar alış yapan müşterilerin
		(SUM(rc.total_spend) * 100.0 / MAX(ts.overall_sales))::numeric,
		2
	) AS repeat_customer_revenue_pct --gecici tabloda tekrar alım yapan müşterilerin gelir % hesaplandı
FROM repeat_customer rc
CROSS JOIN total_sales ts;
	
/* customer_unique_id  -> müşteri kimliği customer tablosunda
 * price -> gelir order_items  tablosunda 
 * order_id -> sipariş sayısı , order_status -> sipariş durumu order tablosunda 
 * customer_id ->JOIN  komutu ile customers ve order  tablosunda ortak noktadır iki tablo arasında ilişki kuruldu 
 * order_id ->JOIN  komutu ile order_items ve order  tablosunda ortak noktadır iki tablo arasında ilişki kuruldu 
 * Sadece teslim edilen siparişleri (order_status = 'delivered') dediği için datada WHERE komutu ile gruplama yapılır, filitrelenir 
 * Where ile gruplandırılmış veride tekrar alım ayapan müşteri sayı GROUP BY ile gruplanır 
 * COUNT(DISTINCT order_id) ile  sipariş sayısını order tablosundan saydırırız 
 * CTE ile geçiçi tablo oluşturuldu  tekrar alımlar kontrol edilir;
 * WITH ile  customer_orders geçiçi tablo oluşturuldu 
 * customer_orders geçiçi tabloda repeate_customer ile takrar eden müşteriler 1 den fazla alışveriş yapanlar bulundu 
 * customer_orders geçiçi tabloda total_sales ile toplam satışa bakıldı 
 * customer_orders geçiçi tabloda COUNT (*) AS repeate_customer_count ile  tekrar alım yapan müşteri sayısı bulundu
 * ROUND() ile tekrar alış yapan müşterilerin,toplam satış içindeki yüzdesini hesapladı ve 2 basamaklı hale getirdi
 * SUM(rc.total_spend) tekrar alış yapan müşterilerin toplam harcaması 
 * 	MAX(ts.overall_sales) sistemdeki toplam satış geliri yani sistemdeki toplam gelir (overall total revenue)bulundu 
 * /
----------------------------------------------

/* 6.Soru:  
En yüksek gelir getiren 10 eyaleti bulun.  
Çözüm için Öneri:  
Müşteri sayısını (customer_unique_id) ve toplam geliri (price + freight_value) hesaplayın. 
customers, orders ve order_items’ı customer_id ve order_id ile birleştirin. 
Sadece teslim edilen siparişleri kullanın. 
customer_state ile gruplandırın.
*/
 **/


SELECT * FROM olist_customers_dataset ocd 

SELECT * FROM olist_order_items_dataset ooid 

SELECT * FROM olist_orders_dataset ood 

WITH status_revenue AS ( --- geçiçi tablo oluşturuldu
	SELECT 
		ocd.customer_state, 
		COUNT(DISTINCT ocd.customer_unique_id) AS customer_count, --müşteri sayısı 
        SUM(ooid.price + ooid.freight_value) AS total_revenue ---toplam gelir 
	FROM olist_customers_dataset ocd 
	JOIN olist_orders_dataset ood
		ON ocd.customer_id = ood.customer_id 
	JOIN olist_order_items_dataset ooid 
		ON ood.order_id = ooid.order_id 
	WHERE order_status ='delivered'
	GROUP BY ocd.customer_state )
SELECT * 
FROM status_revenue 
ORDER BY total_revenue DESC
LIMIT 10;


/* customer_id-> customer tablosundan alınır 
 * order_id -> order tablosundan alınır 
 * price -> order_items tablosundan alınır
 * customer_id ->JOIN  komutu ile customers ve order  tablosunda ortak noktadır iki tablo arasında ilişki kuruldu 
 * order_id ->JOIN  komutu ile order ve order-items tablosunda ortak noktadır iki tablo arasında ilişki kuruldu 
 * Sadece teslim edilen siparişleri (order_status = 'delivered') dediği için datada WHERE komutu ile gruplama yapılır, filitrelenir 
 * Where ile filitrelenen veride GROUP BY customer_state ile eyalet bazında gruplama yaptık 
 * CTE ile geçiçi tablo oluşturularak   eyaletlere göre gelir tablosu oluşturulur ;
 * COUNT(DISTINCT ocd.customer_unique_id) müşteri sayısı belirlendi 
 * SUM(ooid.price + ooid.freight_value) toplam gelir belirlendi 
 * WITH status_revenue geçiçi tablo oluşturuldu 
 * SELECT * FROM status_revenue ORDER BY total_revenue DESC LIMIT 10; geçiçi tabloda toplam gelire göre çoktan aza doğru 10 bölge sıralandı  */
---------------------------------------------------

/*7.Soru:  
Kategori bazında ortalama teslimat süresini (gün cinsinden) hesaplayın.  
Çözüm için Öneri:  
order_purchase_timestamp ile order_delivered_customer_date arasındaki farkı (DATE_PART('day', ...)) kullanın.
orders, order_items ve products’ı order_id ve product_id ile birleştirin. 
Teslim edilen siparişleri ve null olmayan teslimat tarihlerini (order_delivered_customer_date IS NOT NULL) filtreleyin.
product_category_name ile gruplandırın. */

SELECT * FROM  olist_orders_dataset ood 

SELECT * FROM olist_products_dataset opd

SELECT * FROM olist_order_items_dataset ooid 


SELECT 
	opd.product_category_name,
	ROUND(AVG(DATE_PART('day',
		CAST(ood.order_delivered_customer_date AS TIMESTAMP)
		- CAST(ood.order_purchase_timestamp AS TIMESTAMP )))::numeric,2) AS avg_delivery_days
FROM  olist_orders_dataset ood
JOIN olist_order_items_dataset ooid 
	ON ood.order_id = ooid.order_id 
JOIN olist_products_dataset opd 
	ON ooid.product_id = opd.product_id 
WHERE ood.order_status = 'delivered'
	AND ood.order_delivered_customer_date IS NOT NULL 
	AND ood.order_delivered_customer_date <> ''
	AND ood.order_purchase_timestamp IS NOT NULL
	AND ood.order_purchase_timestamp <> ''
GROUP BY product_category_name
ORDER BY avg_delivery_days 


/*order_status -> order tablosundan
 *order_delivered_customer_date ->order tablosundan
 *orders, order_items ->order tablosundan
 *product_category_name -> product tablosunda   
 *product _id -> order_items, product tablosundan 
 *order_id-> JOIN  komutu ile order_itams ve order  tablosunda ortak noktadır iki tablo arasında ilişki kuruldu 
 *product_id-> JOIN  komutu ile product ve order_items  tablosunda ortak noktadır iki tablo arasında ilişki kuruldu 
 *Teslim edilen siparişleri, null olmayan teslimat tarihleri ve ''  WHERE - AND komutları ile data filitrelenir
 *Ürün kategori ismi ile (product_category_name) GROUP BY kullanılarak gruplama yapıldı 
 *Tahmin edilen teslimat süresi ile teslim edilen teslimat süresi arasındaki tarih farkı alabilmek için tarihler VARCHARdan TIMESTAMP dönüştürüldü
 *  */
-------------------------------

/*8.Soru:  
En yüksek iade oranına sahip ürün kategorilerini bulun.  
Çözüm için Öneri:  
İptal edilen veya kullanılamayan siparişleri (order_status IN ('canceled', 'unavailable')) kullanın.
orders, order_items ve products’ı order_id ve product_id ile birleştirin. 
product_category_name ile gruplandırın. 
İade oranını COUNT(CASE ...) ile hesaplayın.  */

SELECT * FROM olist_products_dataset opd 

SELECT * FROM olist_order_items_dataset ooid 

SELECT * FROM olist_orders_dataset ood 

SELECT 
	opd.product_category_name,
	COUNT(DISTINCT ood.order_id )AS total_orders, ---sipariş sayısı 
	COUNT (DISTINCT CASE
		  WHEN ood.order_status  IN ('canceled', 'unavailable')
		  THEN ood.order_id 
	END) AS  return_orders,--- iptal edilen /gelen siparişler 
	ROUND (
		COUNT (DISTINCT CASE 
			WHEN ood.order_status IN ('canceled','unavailable') 
			THEN ood.order_id 
		END) * 100 /
		COUNT(DISTINCT ood.order_id ),2) AS return_percentage --iade oranı (%)
FROM olist_orders_dataset ood
JOIN olist_order_items_dataset ooid 
	ON ood.order_id = ooid.order_id 
JOIN olist_products_dataset opd 
	ON ooid.product_id = opd.product_id 
GROUP BY opd.product_category_name 
ORDER BY return_percentage DESC;


/*product_category_name -> product tablosundan 
 *order_id-> order_items tablosundan 
 *order_status-> order tablosundan alınacak 
 *order_id ->JOIN  komutu ile order ve order_items  tablosunda ortak noktadır iki tablo arasında ilişki kuruldu 
 *product_id ->JOIN  komutu ile product ve order_items  tablosunda ortak noktadır iki tablo arasında ilişki kuruldu
 * ana veride filitre yapılmadan ürünlerin kategori ismiyle GROUP BY kullanılarak gruplama yapıldı 
 * COUNT(DISTINCT ood.order_id) ile sipariş sayısını bulduk. Bu toplam sipariş sayısından iptal edilen ve kullanılmayan siparişler bulunacak 
 * Round bölümünde bu siparişlerin yüzdesi hesaplandı 
  */

--------------------------------------
/* 9.Soru:  
En yüksek satış yapan 10 satıcıyı ve kategorilerini bulun.  
Çözüm için Öneri:  
Toplam geliri (price + freight_value) hesaplayın.
order_items, products ve orders’ı order_id ve product_id ile birleştirin. 
Teslim edilen siparişleri kullanın.
seller_id ve product_category_name ile gruplandırın.  */

SELECT * FROM olist_products_dataset opd 

SELECT * FROM olist_order_items_dataset ooid 

SELECT * FROM olist_orders_dataset ood 

SELECT 
	ooid.seller_id,
	opd.product_category_name,
	SUM(ooid.price + ooid.freight_value) AS total_revenue
FROM olist_orders_dataset ood  
JOIN olist_order_items_dataset ooid 
	ON ood.order_id = ooid.order_id 
JOIN olist_products_dataset opd 
	ON ooid.product_id = opd.product_id 
WHERE ood.order_status ='delivered'
GROUP BY ooid.seller_id ,opd.product_category_name 
ORDER BY total_revenue DESC 
LIMIT 10;


/*order_id-> order_items tablosundan 
 *product_id -> product tablosundan 
 *order_status -> order tablosundan gelir 
 *order_id ->->JOIN  komutu ile order ve order_items  tablosunda ortak noktadır iki tablo arasında ilişki kuruldu
 *product_id->JOIN  komutu ile product ve order_items  tablosunda ortak noktadır iki tablo arasında ilişki kuruldu
 *Teslim edilen siparişleri kullanın dediği için ana data WHERE komutu ile gruplandırılır filitrelenir. 
 *Filitrelenmiş data GROUP BY kullanarak  seller_id ve product_category_name ile gruplandırıldı 
 *Sum ile toplam gelir hesaplandı .ORDER BY DESC ile çoktan aza doğru sıralama yapıp , ilk 10 ürün LIMIT ile seçildi 
 */

-----------------------------------------------------------------

/*10.Soru:  
Hafta içi ve hafta sonu sipariş sayılarını ve gelirlerini karşılaştırın.  
Çözüm için Öneri:  
order_purchase_timestamp’tan EXTRACT(DOW, ...) ile günleri ayırın (0,6 = hafta sonu). 
orders ve order_items’ı order_id ile birleştirin.
Teslim edilen siparişleri kullanın.
day_type ile gruplandırın.
Geliri price + freight_value ile hesaplayın.*/


SELECT * FROM olist_order_items_dataset ooid 

SELECT * FROM olist_orders_dataset ood 

SELECT 
	CASE 
		WHEN EXTRACT(DOW FROM CAST (order_purchase_timestamp AS TIMESTAMP)) IN (0,6)
		THEN 'Haftasonu'
		ELSE 'Haftaiçi'    --Siparişin haftaiçi mi haftasonu mu verildiğini belirledik
	END AS day_type,
	COUNT (DISTINCT (ood.order_id)) AS order_count,
	SUM ( ooid.price + ooid.freight_value ) AS sum_reveneu
FROM olist_orders_dataset ood 
JOIN olist_order_items_dataset ooid 
	ON ood.order_id = ooid.order_id 
WHERE ood.order_status = 'delivered' -- teslim edilen tarihlerde filitre yapıldı 
 	AND ood.order_purchase_timestamp IS NOT NULL -- tarihteki boşluklar null değerler temizlendi 
  	AND ood.order_purchase_timestamp <> ''
GROUP BY day_type
ORDER BY day_type;


/*order_purchase_timestamp-> order tablosundan
 *price -> order_items tablosundan 
 *order_id ->->JOIN  komutu ile order ve order_items  tablosunda ortak noktadır iki tablo arasında ilişki kuruldu
 *Teslim edilen siparişleri kullanın dediği için ana data WHERE komutu ile gruplandırılır filitrelenir. 
 *Filitrelenmiş data GROUP BY kullanarak day_type ile gruplandırıldı
 *CASE WHEN END ile siparişin haftaiçimi haftasonumu olduğunu kotrol ettik  */






















