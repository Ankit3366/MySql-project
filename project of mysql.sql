CREATE DATABASE SalesDB;
USE SalesDB;
CREATE TABLE retail_sales (
    OrderID INT PRIMARY KEY,
    OrderDate DATE,
    CustomerName VARCHAR(255),
    City VARCHAR(100),
    ProductName VARCHAR(255),
    Category VARCHAR(100),
    Quantity INT,
    UnitPrice FLOAT);
    select*FROM retail_sales;
    
    
    -- CALCULATE TOTAL REVENUE
    alter table retail_sales add column revenue int;
    update retail_sales set revenue=Quantity*unitPrice;
        alter table retail_sales add column total_revenue int;
    
    UPDATE retail_sales set total_revenue=(select total_revenue from
    (select sum(revenue) as total_revenue from retail_sales)
    as t
    );
    
     -- TOTAL QUANTITY SOLD PER PRODUCT
     select productname, sum(quantity) as total_quantity from retail_sales group by productname;
     
     -- LIST ALL THE ORDERS FROM SPECIFIC CITY
     select city, orderDate from retail_sales order by city;
     
     -- SHOW CUSTOMER WISE TOTAL REVENUE
     select CUSTOMERNAME,SUM(revenue)as revenue_per_person from retail_sales group by customerName
     order by revenue_per_person desc;
     
     
     -- TOP 10 CUSTOMER BY TOTAL SPEND , SORTED BY REVENUE
     
       select CUSTOMERNAME,SUM(revenue)as revenue_per_person from retail_sales group by customerName
     order by revenue_per_person desc
     limit 10;
     
     -- REVENUR BY MONTH ( GROUP BY EXTRACTED MONTH FROM ORDER DATE)
     
     SELECT sum(revenue),month(orderdate)as month from retail_sales group by month;
     select*from retail_sales;
     
     
     select month (orderdate) as order_month,
     sum(revenue) as monthly_revenue,
     date_format(orderdate,'%M,%Y') as full_month_error from retail_sales
     group by order_month,full_month_error order by order_month;
     
     
     select*from retail_sales;
     
     
     -- CITY WISE VERAGE ORDER VLUE
     select city as city, avg(revenue) as avg_order_value from retail_sales
        group by city order by city;
        
        
         -- TOP 5 PRODUCT WITH HIGHEST TOTAL REVENUE
         
         SELECT*FROM retail_sales;
         
         select productname,sum(revenue) as rev from retail_sales
         group by productname
         order by rev
         desc
         limit 5;
         
         
          -- BOTTOM 5 PRODUCT BY TOTAL QUANTITY SOLD 
          
          select productname,sum(quantity) as qty from retail_sales
          group by productname
          order by qty
          limit 5;
          
          
          
 -- Level 3 – Advanced SQL Tasks
 

-- Rank products by quantity sold using RANK() or DENSE_RANK()
 select productname,sum(quantity) , rank() over(order by sum(quantity) desc) from retail_sales
 group by productname;
 
 
 -- DENSE RANK
 
 select productname,sum(quantity) , dense_rank() over(order by sum(quantity) desc) from retail_sales
 group by productname;
 
 
 -- Customer LTV (Lifetime Value): Show total spend and number of orders per customer
 select customerName ,
 count(orderid)as num_of_order_per_customer,
 sum(revenue)as sum_rev from retail_sales
 group by customername 
 order by sum_rev
 desc;
 
 
 --  Repeat customer check: Customers who placed more than 1 order
 
 select customername,count(orderid) as orders from retail_sales
 group by customername
 having count(orderid)>1;
 
 
 
 
 -- 📈 Daily revenue with 7-day rolling average (if supported using OVER() window)
 
 SELECT 
    CustomerName,
    OrderID,
    OrderDate
FROM RETAIL_SALES
WHERE CustomerName IN (
    SELECT CustomerName
    FROM RETAIL_SALES
    GROUP BY CustomerName
    HAVING COUNT(DISTINCT OrderID) > 1
)
ORDER BY CustomerName, OrderDate;
select*from retail_sales;


SELECT 
    OrderDate,
    SUM(Revenue) AS daily_revenue,
    AVG(SUM(Revenue)) OVER (
        ORDER BY OrderDate 
        ROWS BETWEEN 6 PRECEDING AND CURRENT ROW
    ) AS rolling_avg_7_day from retail_sales
    group by orderdate order by orderdate;
 
 
 
-- ❌Customers who placed only one order (Use subquery or COUNT() + GROUP BY
select customername, count(orderid) as orders  from retail_sales
group by orderid
having orders=1;


� Level 4 – Expert/Bonus Challenges

 -- Find the first and last purchase date of each customer
 
 select*from retail_sales;
 
 select customername,
 max(orderdate) as last_purchase,
 min(orderdate) as first_purchase
 from retail_sales group by customername
 order by customername;
 
 
 -- � Find products that are top-selling in one city but low-selling in others
 
 
 WITH cs AS (
    SELECT ProductName, City, SUM(Quantity) AS qty
    FROM retail_sales
    GROUP BY ProductName, City
),
cr AS (
    SELECT *,
        RANK() OVER (PARTITION BY ProductName ORDER BY qty DESC) AS rnk,
        MIN(qty) OVER (PARTITION BY ProductName) AS min_qty,
        MAX(qty) OVER  (PARTITION BY ProductName) AS max_qty
    FROM cS 
)
SELECT
    ProductName,
    City AS TopSellingCity,
    qty AS QtyInTopCity,
    min_qty AS QtyInOtherCities
FROM cr
WHERE rnk = 1 AND min_qty < (max_qty * 0.3)
ORDER BY productname;


-- � Revenue variance by month using window functions

WITH MonthlyRevenue AS (
    SELECT
        DATE_FORMAT(OrderDate, '%Y-%m') AS Month,
        SUM(Quantity * UnitPrice) AS Revenue
    FROM retail_sales
    GROUP BY Month
)

SELECT
    Month,
    Revenue,
    LAG(Revenue) OVER (ORDER BY Month) AS PrevMonthRevenue,
    Revenue - LAG(Revenue) OVER (ORDER BY Month) AS RevenueVariance
FROM
    MonthlyRevenue
ORDER BY Month;




-- 🧾 Create a SQL View that acts like a business dashboard:
-- Columns: customer_name, total_orders, total_revenue, avg_order_value, last_order_date

select*from retail_sales;
create view business_dashboard_ AS
select customername, count(orderid) as  revenue, sum(revenue) as total_revenue,avg(unitprice)as avg_order_value,
max(orderdate)
from retail_sales group by customername;

select*from business_dashboard_ limit 100;
