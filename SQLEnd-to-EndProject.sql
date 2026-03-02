--
--SQL End-to-End Projesi e-ticaret veri tababnını  oluşturmak 

--Oluşturulacak tablolar:
/* 1. Customer (Müşteriler)
 * 2. Orders (Şiparişler)
 * 3. Product (Ürünler)
 * 4. Categories (Ürün Kategorileri)
 * 5. Payments (Ödemeler)
 * 6. Order_Items (Sipariş Öğeleri) 
 */ 


---* Customers (Müşteriler) Tablosu 

   DROP TABLE IF EXISTS customers ;
   
   CREATE TABLE customers (  
   		customer_id VARCHAR(100) UNIQUE PRIMARY KEY, --id numarası varchar (sayı rakam özel karakter gibi) ve unique olarak üretir 
   		first_name VARCHAR(50) NOT NULL, ---NOT NULL ile boş bırakılamayacağını bildirir zorunlu alan 
   		last_name VARCHAR(50) NOT NULL ,
   		email VARCHAR(100) NOT NULL UNIQUE ,
   		phone NUMERIC(50) NOT NULL,
   		address VARCHAR(250) NOT NULL,
   		city VARCHAR(50) NOT NULL,
		postal_code VARCHAR(50) NOT NULL,
   		country VARCHAR(100) NOT NULL 
   		);

	SELECT *FROM customers c 
	
	-- Customers (Müşteriler) Tablosuna veri girişi yapılmıştır 
	
	INSERT INTO customers (customer_id,first_name, last_name, email, phone, address, city, postal_code, country) VALUES
	('A0','Ahmet','Yılmaz','ahmet.yilmaz@example.com',5321234567,'Atatürk Cad. No:12', 'Istanbul','34000','Turkey'),
	('A1','Ayşe', 'Kara', 'ayse.kara@example.com', 5339876543,'Cumhuriyet Mah. No:5', 'Ankara','06000', 'Turkey'),
	('A2','Mehmet', 'Demir', 'mehmet.demir@example.com', 5345556677,'Atakent Sok. No:23', 'Izmir','35000', 'Turkey')
	
 -------------------------------------------------------
   	
   	  ---* Categories (Ürün Kategorileri) Tablosu 

   	DROP TABLE IF EXISTS categories ;
   
   	CREATE TABLE categories(  
   		category_id  SERIAL PRIMARY KEY,
   		category_name VARCHAR(100) UNIQUE
		);
	 SELECT * FROM categories
	   	
	 ---* Categories (Ürün Kategorileri) Tablosu veri girişi yapılmıştır 
	 ---category_id sistem seri (otomatik olarak ) benzersiz üreteceği için INSERT INTO categories() VALUES  yazılmadı .
	 
	 INSERT INTO categories (category_name)VALUES 
	 ('Elektronik'),
	 ('Ev Aletleri'),
	 ('Kitap');
	   
	   	------------------------
	  	---* Products (Ürünler) Tablosu 
	 -- Ürünler categorik olduğu için category id Foreing key olarak tanımlandı 

   	DROP TABLE IF EXISTS products ;
   
   	CREATE TABLE products (  
   		product_id SERIAL PRIMARY KEY,
   		category_id INT,
   		customer_id VARCHAR(100),
   		product_name VARCHAR(100),
   		price NUMERIC (10,2), -- (10,2)toplam 10 basamak , sonra iki basamak getir  
   		stock_quantity INT, -- stok miktarı 
   		FOREIGN KEY (category_id) REFERENCES Categories(category_id),
   		FOREIGN KEY (customer_id) REFERENCES Customers(customer_id)
   		);
   
   	SELECT * FROM products p 
	  
   	
   	---* Products (Ürünler) Tablosu veri girişi yapılmıştır 
   	---product_id sistem seri (otomatik olarak ) benzersiz üreteceği için INSERT INTO products() VALUES  yazılmadı 
   	--- burda category_id serial olarak üretilmez categories tablodan alınır 
   	
   	INSERT INTO products (category_id,customer_id,product_name, price, stock_quantity) VALUES 
   	(1, 'A1','Laptop', 25000.00, 15),
   	(2, 'A0','Elektrikli Süpürge', 5500.50, 30),
   	(3,'A2','Roman Kitabı', 320.75, 100);
   
   	------------------------------
  
 -- * Order (Siparişler) Tablosu 
 -- Müşteriler sipariş verdiği için costomers id Foreing key olarak tanımlandı 
 -- Siparişte ürün olduğu için  product id Foreing key olarak tanımlandı   	
   	  	   	
	DROP TABLE IF EXISTS orders  ;
 
	CREATE TABLE orders(  
   		order_id  SERIAL UNIQUE ,
   		customer_id VARCHAR(100),
   		product_id INT,
   		status VARCHAR(20), --Siparişin mevcut durumunu tutar.status (pending =işleniyor, shipped= kargoda, delivered= müşteriye ulaştı, canceled=iptal)
   		order_date DATE DEFAULT CURRENT_TIMESTAMP, --created_at sütunu otomatik olarak o anki tarih ve saati alır.
   		PRIMARY KEY (customer_id,product_id),
   		FOREIGN KEY (customer_id) REFERENCES Customers(customer_id),
   		FOREIGN KEY (product_id) REFERENCES Products (product_id)
		);

	SELECT * FROM orders

	---* Orders (Şipariler) Tablosu veri girişi yapılmıştır 
   	---order_id sistem seri (otomatik olarak ) benzersiz üreteceği için INSERT INTO products() VALUES  yazılmadı
   	---order_date default değeri sipariş verildiği an olduğu için oda otomatik olarak gelecek . 
	---customer_id,product_id ile bağlantı kurulduğu için bu verileri customers ve products tablolarından alınmıştır 
   	
	INSERT INTO orders (customer_id,product_id,status)VALUES
	('A0', 2, 'pending'),
	('A1', 1, 'shipped'),
	('A2', 3, 'delivered');
	
	---------------------------------------------
	
	   ---#Payments (Ödemeler) Tablosu 
   
   	DROP TABLE IF EXISTS payments  ;
 
   	CREATE TABLE payments(  
   		payments_id SERIAL PRIMARY KEY,
   		order_id INT,
   		payment_type VARCHAR(50), -- ödeme tipi credit card = kredi kart, paypal= oline ödeme , cash= nakit 
   		amount NUMERIC (10,2),   	 -- (10,2)toplam 10 basamak , sonra iki basamak getir  	 
   		payment_date DATE DEFAULT CURRENT_TIMESTAMP, --created_at sütunu otomatik olarak o anki tarih ve saati alır.
   		CONSTRAINT fk_order --Yani ilişkiyi bire-bir (1-1) yapmak. Bir şipariş bir ödeme alabilir 
        FOREIGN KEY (order_id)
        REFERENCES orders(order_id)
		);
   	
    SELECT * FROM payments
 
    ---*Payments (Ödemeler) Tablosu  veri girişi yapılmıştır 
   	---payments_id sistem seri (otomatik olarak ) benzersiz üreteceği için INSERT INTO products() VALUES  yazılmadı
    ---payment_date default değeri sipariş verildiği an olduğu için oda otomatik olarak gelecek .
   	---order_id ile bağlantı kurulduğu için bu verileri orders tablolarından alınmıştır 
    
    INSERT INTO payments (order_id, payment_type, amount)VALUES
    (1, 'credit card', 1500.00),
    (2, 'paypal', 899.99),
	(3, 'cash', 250.50);
    
      -----------------------------------------------------
    
      --- Order_Items (Sipariş Öğeleri) Tablosu 
   
   	DROP TABLE IF EXISTS order_items  ;
 
   /*CREATE TABLE order_items(  
   		order_items_id SERIAL PRIMARY KEY, 2NF kontrolündeki hata yeri 
   		order_id INT,
   		product_id INT,
   		quantity INT, -- kaç adet alınmış 
   		unit_price NUMERIC (10,2),  --her bir ürün için ödenecek tutar  (10,2)toplam 10 basamak , sonra iki basamak getir  	 
   		FOREIGN KEY (order_id) REFERENCES Orders(order_id),
   		FOREIGN KEY (product_id) REFERENCES Products(product_id) 
   		);

    SELECT * FROM order_items */
    
	CREATE TABLE order_items(  
   		order_items_id SERIAL UNIQUE , --eşsiz seri şekilde ıd oluşturur primary key değildir. 
   		order_id INT,
   		product_id INT,
   		quantity INT, -- kaç adet alınmış 
   		unit_price NUMERIC (10,2),  --her bir ürün için ödenecek tutar  (10,2)toplam 10 basamak , sonra iki basamak getir 
   		PRIMARY KEY (order_id,product_id), 
   		FOREIGN KEY (order_id) REFERENCES Orders(order_id),
   		FOREIGN KEY (product_id) REFERENCES Products(product_id) 
   		);

    SELECT * FROM order_items
    
    ---*Order_Items (Sipariş Öğeleri) Tablosu   veri girişi yapılmıştır 
   	---payments_id sistem seri (otomatik olarak ) benzersiz üreteceği için INSERT INTO products() VALUES  yazılmadı
    ---payment_date default değeri sipariş verildiği an olduğu için oda otomatik olarak gelecek .
   	---order_id ile bağlantı kurulduğu için bu verileri orders tablolarından alınmıştır 
    
    INSERT INTO order_items (order_id, product_id, quantity, unit_price) VALUES
	(1, 1, 2, 750.00),   -- 1. siparişte 1. üründen 2 adet
	(1, 2, 1, 899.99),   -- 1. siparişte 2. üründen 1 adet
	(2, 3, 3, 250.50);   -- 2. siparişte 3. üründen 3 adet
    
   ---------------------- 
   	
/*  1NF KONTROLÜ (First Normal Form) 
  Her bir sütunda tek değer olmalı, tekrar eden değer olmamalı   
   customers,
   orders, 
   products,
   categories,
   payments, 
   order_items  tabloları primary key benzersiz satır özelliği olduğu için tekrar eden değer yoktur 
   SQL properties indexte uniquenin V olması benzersiz değer olduğunu gösterir 
    */
   

/*  2NF KONTROLÜ (Second Normal Form) 
  Her sütun anahtar sütunla tamamen ilişkili olmalı 
   - customers tablosunda -> costomer_id primary key 
   - orders tablosunda -> order_id primary key 
   - products tablosunda -> product_id primary key 
   - categories tablosunda -> category_id primary key 
   - payments tablosunda -> payment_id primary key 
   - order_items tablosunda -> order_item_id primary key   tanımlanmıştı.
   Realition ileşkisel tablolarında order_item tablosu products ve order tablosuna bağlandı . order_item_id primary key olarak tanımlı olduğu için 
   diğer tablolarada veri girişi yaparak tekrarlanan veriler oluşacaktır. Bunu önlemek için order_item_id SERIAL UNIQUE düzeltilir. 
   order_item tablosunda create edilirke  Primer key nerden alınacağı belirtilir. 


   */
  --------------------------------------------------- 
   
	--- *Veritabanı İlişkilerinin Doğruluğunu Kontrol Etme*
	---JOIN ON  komutlarını kullanarak tabloları birleştirip ilişkileri kontrol edin. 
	
	--- 1. Customer → Orders İlişkisi
	
	SELECT * FROM customers c 
	
	SELECT *FROM orders o
	
	SELECT 
		c.customer_id,
		c.first_name ,
		c.last_name,
		o.order_id,
		o.status,
		o.order_date 
	FROM customers c 
	JOIN orders o 
	ON c.customer_id = o.customer_id   -- kod çalıştığı için İlişki vardır . One-to Many bir çok ilişki vardır  
	
	
	----2. Customer → Products İlişkisi
	
	SELECT * FROM customers c 
	
	SELECT *FROM products p 
	
	SELECT 
		c.first_name,
		c.last_name, 
		c.email,
		p.category_id,
		p.product_name,
		p.price,
		p.stock_quantity 
	FROM customers c 
	JOIN products p 
	ON c.customer_id = p.customer_id  -- kod çalıştığı için İlişki vardır . One-to Many bir çok ilişki vardır  
	
	--- 3. Orders -> Products İlişkisi	
	
	SELECT *FROM orders o
	
	SELECT *FROM products p 
	
	SELECT 
		o.order_id,
		o.status,
		o.order_date,
		p.product_name,
		p.price,
		p.stock_quantity 
	FROM orders o
	JOIN products p
	ON o.product_id = p.product_id  -- kod çalıştığı için ilişki doğrudur . Many-to-Many (Çok çok )ilişki vardır 
	
	--- 4. Products -> Categories İlişkisi	
	
	SELECT *FROM products p 
	
	SELECT *FROM categories c 
	
	SELECT
		p.product_id,
		p.product_name,
		p.price,
		p.stock_quantity,
		c.category_name 
	FROM products p
	JOIN categories c 
	ON p.category_id =c.category_id   -- kod çalıştığı için ilişki vardır . One-to Many bir çok ilişki vardır  
	
	---5 Orders → Payments İlişkisi
	
	SELECT *FROM orders o  
	
	SELECT *FROM payments p 
	
	SELECT 
		o.status,
		o.order_date,
		o.customer_id,
		o.product_id, 
		p.payments_id,
		p.payment_type,
		p.amount,
		p.payment_date 
	FROM orders o  
	JOIN payments p 
	ON o.order_id = p.order_id   -- kod çalıştığı için ilişki vardır. One-to-One birebir ilişki vardır. her sipariş için bir ödeme 
	
	--6. Orders → Order_Items İlişkisi
	
	SELECT *FROM orders o 
	
	SELECT *FROM order_items oi  
	
	SELECT 
		o.status,
		o.order_date,
		oi.quantity,
		oi.unit_price,
		oi.product_id 
	FROM orders o 
	JOIN order_items oi 
	ON o.order_id = oi.order_id  -- kod çalıştığı için ilişki doğrudur 
	
	---7. Product → Order_Items İlişkisi
	
	SELECT *FROM products p 
	
	SELECT *FROM order_items oi  
	
	SELECT 
		p.category_id,
		p.product_name,
		p.price,
		p.stock_quantity,
		oi.order_items_id,
		oi.order_id ,
		oi.quantity,
		oi.unit_price 
	FROM products p 
	JOIN order_items oi 
	ON p.product_id = oi.product_id -- kod çalıştığı için ilişki doğrudur 
	
	/* Oluşacak herhangi bir sorunda DROP TABLE IF EXISTS tablo adı dosya silmek gerekirse tablolar ilişkili olduğu için belirli sırada silinmelidir 
	 * DROP TABLE Sırası;
	 * 1. Orders_Items Tablosu 
	 * 2. Payments Tablosu
	 * 3. Orders Tablosu
	 * 4. Customers Tablosu
	 * 5. Products Tablosu 
	 * 6. Categories Tablosu
	 * 
	 * 
	 * Silinen tabloları Create Etme sırası 
	 * 1. Customers Tablosu
	 * 2. Categories Tablosu
	 * 3. Products Tablosu 
	 * 4.Orders Tablosu
	 * 5. Payments Tablosu
	 * 6.Orders_Items Tablosu
	*/
	
	

	
	