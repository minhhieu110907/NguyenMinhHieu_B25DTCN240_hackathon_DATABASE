CREATE DATABASE hackathon;
USE hackathon;

-- Tạo bảng Customers
CREATE TABLE Customers(
	customer_id VARCHAR(5) PRIMARY KEY NOT NULL,
    full_name VARCHAR(100) NOT NULL,
    email VARCHAR(100) NOT NULL UNIQUE,
    phone VARCHAR(15) NOT NULL UNIQUE
); 

-- Tạo bảng Brands
CREATE TABLE Brands(
	brand_id VARCHAR(5) PRIMARY KEY NOT NULL,
    brand_name VARCHAR(100) NOT NULL UNIQUE
); 


-- Tạo bảng Products
CREATE TABLE Products(
	product_id VARCHAR(5) PRIMARY KEY NOT NULL,
    product_name VARCHAR(100) NOT NULL,
    brand_id VARCHAR(5) NOT NULL,
    price DECIMAL(10, 2) NOT NULL,
    stock INT,
    FOREIGN KEY(brand_id) REFERENCES Brands(brand_id)
); 


-- Tạo bảng Orders 
CREATE TABLE Orders(
	order_id INT PRIMARY KEY AUTO_INCREMENT NOT NULL,
    customer_id VARCHAR(5) NOT NULL,
    product_id VARCHAR(5) NOT NULL,
    status ENUM('Pending', 'Completed', 'Cancelled'),
    order_date DATE NOT NULL,
    FOREIGN KEY(customer_id) REFERENCES Customers (customer_id),
    FOREIGN KEY(product_id) REFERENCES Products (product_id)
); 


-- Thêm bảng Customers
INSERT INTO Customers (customer_id, full_name, email, phone)
VALUES 
('C01', 'Nguyễn Văn An', 'an.nv@gmail.com', '0911111111'),
('C02', 'Nguyễn Thị Mai', 'mai.nt@gmail.com', '0922222222'),
('C03', 'Trần Quang Hải', 'hai.tq@gmail.com', '0933333333'),
('C04', 'Phạm Bảo Ngọc', 'ngoc.pb@gmail.com', '0944444444'),
('C05', 'Vũ Đức Đam', 'dam.vd@gmail.com', '0955555555');


-- Thêm bảng Brands
INSERT INTO Brands (brand_id, brand_name)
VALUES 
('B01', 'Apple'),
('B02', 'Samsung'),
('B03', 'Sony'),
('B04', 'Dell');


-- Thêm bảng Products
INSERT INTO Products (product_id, product_name, brand_id, price, stock)
VALUES 
('P01', 'iPhone 15 Pro Max', 'B01', 30000000.00, 10),
('P02', 'MacBook Pro M3', 'B01', 45000000.00, 5),
('P03', 'Galaxy S24 Ultra', 'B02', 25000000.00, 20),
('P04', 'PlayStation 5', 'B03', 15000000.00, 8),
('P05', 'Dell XPS 15', 'B04', 35000000.00, 15);


-- Thêm bảng Orders
INSERT INTO Orders (order_id, customer_id, product_id, status, order_date)
VALUES 
(1, 'C01', 'P01', 'Pending', '2025-10-01'),
(2, 'C02', 'P03', 'Completed', '2025-10-02'),
(3, 'C01', 'P02', 'Completed', '2025-10-03'),
(4, 'C04', 'P05', 'Cancelled', '2025-10-04'),
(5, 'C05', 'P01', 'Pending', '2025-10-05');

-- Cập nhật giá và số lượng tồn kho của sản phẩm ID 'P05'.
UPDATE Products 
SET price = price * 1.05, stock = stock + 10
WHERE product_id = 'P05';

-- Cập nhật số điện thoại cho khách hàng có ID 'C03'.
UPDATE Customers
SET phone = '0999999999'
WHERE customer_id = 'C03';

-- Xoá sản phẩm có trạng thái 'Completed' và ngày đặt hàng trước '2025-10-03'.
DELETE FROM Orders
WHERE status = 'Completed'
AND order_date < '2025-10-03';


-- Truy xuất sản phầm có giá nằm trong đoạn [15000000,30000000] và hàng tồn kho lớn hơn 0.
SELECT product_id, product_name, price
FROM Products
WHERE price BETWEEN 15000000 AND 30000000
AND stock > 0;


-- Truy xuất thông tin khách hàng có họ là Nguyễn 
SELECT full_name, email 
FROM Customers
WHERE full_name LIKE 'Nguyễn %';

-- Truy xuất thông tin sản phẩm có thứ tự đặt hàng giảm dần
SELECT order_id, customer_id, order_date
FROM Orders 
ORDER BY order_date DESC;


-- Truy xuất 3 sản phẩm có giá giảm dần
SELECT * 
FROM Products
ORDER BY price DESC
LIMIT 3;


-- Truy xuất thông tin 2 sản phầm bỏ qua 2 sản phầm
SELECT product_name, stock
FROM Products
LIMIT 2 OFFSET 2;

-- Hiển thị danh sách gồm: order_id, full_name (của khách hàng), product_name (của sản phẩm) và order_date. Chỉ lấy những đơn hàng đang có trạng thái 'Pending'
SELECT  o.order_id, c.full_name, p.product_name, o.order_date
FROM Orders o
JOIN Products p ON o.product_id = p.product_id
JOIN Customers c ON o.customer_id = c.customer_id
WHERE status = 'Pending';

-- Liệt kê tất cả các Thương hiệu (Brand) và tên sản phẩm (product_name) thuộc thương hiệu đó. Hiển thị cả những thương hiệu chưa có sản phẩm nào.
SELECT Brands.brand_name AS 'Tên thương hiệu', Products.product_name AS 'Tên sản phẩm'
FROM Brands
LEFT JOIN Products ON Brands.brand_id = Products.brand_id
WHERE Products.brand_id IS NULL;

-- Tính tổng số đơn hàng theo từng trạng thái (status). Kết quả gồm hai cột: status và total_orders.
SELECT status, COUNT(*) AS total_orders
FROM Orders
GROUP BY status;

-- Thống kê số lượng sản phẩm mà mỗi khách hàng đã đặt. Chỉ hiển thị tên khách hàng (full_name) có từ 2 đơn đặt hàng trở lên.
SELECT c1.full_name, COUNT(c1.customer_id) AS 'Số sản phẩm đã đặt'
FROM Orders o1
JOIN Customers c1 ON c1.customer_id = o1.customer_id
GROUP BY c1.full_name
HAVING COUNT(c1.customer_id) > 2;

-- Thống kê số lượng sản phẩm mà mỗi khách hàng đã đặt. Chỉ hiển thị tên khách hàng (full_name) có từ 2 đơn đặt hàng trở lên
SELECT product_id, product_name, price
FROM Products
WHERE price < (
	SELECT AVG(price)
    FROM Products
); 

-- Hiển thị full_name và phone của những khách hàng đã từng đặt mua sản phẩm có tên là 'iPhone 15 Pro Max'.
SELECT full_name, phone
FROM Customers 
WHERE customer_id IN (
		SELECT customer_id
		FROM Orders 
		WHERE product_id IN (
			SELECT product_id 
			FROM Products
			WHERE product_name = 'iPhone 15 Pro Max'
        )
);