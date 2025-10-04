## blinkit analysis

select* from blinkit_grocery_data;
select count(*) from blinkit_grocery_data;

## Fix Column name

ALTER TABLE `blinkit_grocery_data`
CHANGE `ï»¿Item Fat Content` `Iteam Fat Content` VARCHAR(255);

ALTER TABLE `blinkit_grocery_data`
RENAME COLUMN `Iteam Fat Content` TO `Item_Fat_Content`;

ALTER TABLE `blinkit_grocery_data`
CHANGE COLUMN `Item Identifier` `Item_Identifier` VARCHAR(50);

ALTER TABLE `blinkit_grocery_data`
CHANGE COLUMN `Item Type` `Item_Type` VARCHAR(100);

ALTER TABLE `blinkit_grocery_data`
CHANGE COLUMN `Outlet Establishment Year` `Outlet_Establishment_Year` INT;

ALTER TABLE `blinkit_grocery_data`
CHANGE COLUMN `Outlet Identifier` `Outlet_Identifier` VARCHAR(50);

ALTER TABLE `blinkit_grocery_data`
CHANGE COLUMN `Outlet Identifier_[0]` `Outlet_Identifier_0` VARCHAR(50);

ALTER TABLE `blinkit_grocery_data`
CHANGE COLUMN `Outlet Size` `Outlet_Size` VARCHAR(50);

ALTER TABLE `blinkit_grocery_data`
CHANGE COLUMN `Outlet Type` `Outlet_Type` VARCHAR(50);

ALTER TABLE `blinkit_grocery_data`
CHANGE COLUMN `Item Visibility` `Item_Visibility` DECIMAL(10,2);

ALTER TABLE `blinkit_grocery_data`
CHANGE COLUMN `Item Weight` `Item_Weight` DECIMAL(10,5);

ALTER TABLE `blinkit_grocery_data`
CHANGE COLUMN `Total Sales` `Total_Sales` DECIMAL(10,5);
  
select * from blinkit_grocery_data;
 
#### first clean the data 

SELECT DISTINCT Item_Fat_Content FROM blinkit_grocery_data;

UPDATE blinkit_grocery_data
set Item_Fat_Content = 
	CASE 
		WHEN LOWER(TRIM(Item_Fat_Content)) = 'lf' THEN 'Low Fat'
		WHEN LOWER(TRIM(Item_Fat_Content)) = 'reg' THEN 'Regular'
		ELSE Item_Fat_Content
	END;
SET SQL_SAFE_UPDATES = 0;
   
### KPI requirements like : total sales, ave sales, num of items, ave ratings
  
### Total Sales
  
select* from blinkit_grocery_data;  
select sum(Total_Sales) as Total_Sales
from blinkit_grocery_data;
select cast(sum(Total_Sales)/10000 as decimal(10,0)) as Total_Sales_thousand
from blinkit_grocery_data 
where Item_Fat_Content = 'Low Fat';
  
#### AVG Sales

select avg(Total_Sales) as Avg_Sales
from blinkit_grocery_data;   
select cast(avg(Total_Sales)as decimal(10,2)) as Avg_Sales
from blinkit_grocery_data;

select cast(sum(Total_Sales)/1000000 as decimal(10,2)) as Avg_Sales
from blinkit_grocery_data
where Outlet_Establishment_Year = 2022;

# select count(*) as NUM_of_Item from blinkit_grocery_data; 

 select count(*) as NUM_of_Item from blinkit_grocery_data
 where Outlet_Establishment_Year = 2022; 

 select* from blinkit_grocery_data; 
 select cast(avg(Rating) as decimal (10,2) ) as Avg_Rating from blinkit_grocery_data;

 ### Granular requirement: 
 ### total sales by fat content, total sales by item type, fat content by outlet for total sales, total sales by outlet establish  
    
 select Item_Fat_Content,
          cast(sum(Total_Sales)/1000 as decimal(10,1)) as Total_sales_thousand,
          cast(avg(Total_Sales)as decimal(10,2)) as Avg_Sales, # I can run those things individually
          cast(avg(Rating) as decimal (10,2) ) as Avg_Rating,
          count(*) as NUM_of_Item
 from blinkit_grocery_data
 # where Outlet_Establishment_Year = 2020
 group by Item_Fat_Content
 order by Total_sales_thousand DESC
 ;
 # total sales by item type   
select* from blinkit_grocery_data;

select Item_Type,
   cast( sum(Total_Sales) as decimal(10,2)) as Total_Sales,
   cast(avg(Total_Sales) as decimal(10,2) ) as Avg_Sales,
   cast(avg(Rating) as decimal(10,2)) as Avg_Rating,
   count(*) as NUM_of_Rating
from blinkit_grocery_data
group by Item_Type
order by Total_Sales DESC ;

## fat content by outlet for total sales
select* from blinkit_grocery_data;

select Outlet_Identifier_0, Item_Fat_Content,
     cast( sum(Total_Sales) as decimal(10,2)) as Total_Sales,
     cast(avg(Rating) as decimal(10,2)) as Avg_Rating,
     count(*) as NUM_of_Rating
from blinkit_grocery_data
group by Outlet_Identifier_0, Item_Fat_Content
order by Total_Sales DESC ;


select Outlet_Identifier_0, Item_Fat_Content,
      cast( sum(Total_Sales) as decimal(10,2)) as Total_Sales
from blinkit_grocery_data
group by Outlet_Identifier_0, Item_Fat_Content
order by Total_Sales DESC ;


SELECT 
    Outlet_Identifier_0,
    CAST(SUM(CASE WHEN Item_Fat_Content = 'Low Fat' THEN Total_Sales ELSE 0 END) AS DECIMAL(10,2)) AS Low_Fat,
    CAST(SUM(CASE WHEN Item_Fat_Content = 'Regular' THEN Total_Sales ELSE 0 END) AS DECIMAL(10,2)) AS Regular
FROM blinkit_grocery_data
GROUP BY Outlet_Identifier_0
ORDER BY Outlet_Identifier_0;

###  total sales by outlet establish 
SELECT 
    Outlet_Establishment_Year,
    CAST(SUM(Total_Sales) AS DECIMAL(10,2)) AS Total_Sales,
    cast(avg(Total_Sales) as decimal(10,2) ) as Avg_Sales,
    cast(avg(Rating) as decimal(10,2)) as Avg_Rating,
    count(*) as NUM_of_Rating
FROM blinkit_grocery_data
GROUP BY Outlet_Establishment_Year
ORDER BY Outlet_Establishment_Year ASC;

## CHART REQUIREMENTS:
## percentagebof sales by outlet size,sales by outlet location,all metrics outlet type
select* from blinkit_grocery_data;

SELECT 
    Outlet_Size, 
    CAST(SUM(Total_Sales) AS DECIMAL(10,2)) AS Total_Sales,
    CAST((SUM(Total_Sales) * 100.0 / SUM(SUM(Total_Sales)) OVER()) AS DECIMAL(10,2)) AS Sales_Percentage
FROM blinkit_grocery_data
GROUP BY Outlet_Size
ORDER BY Total_Sales DESC;

# sales by outlet location

SELECT 
    Outlet_Identifier_0,
    CAST(SUM(Total_Sales) AS DECIMAL(10,2)) AS Total_Sales,
    CAST(avg(Total_Sales) as decimal(10,2) ) as Avg_Sales,
	CAST((SUM(Total_Sales) * 100.0 / SUM(SUM(Total_Sales)) OVER()) AS DECIMAL(10,2)) AS Sales_Percentage,
    CAST(avg(Rating) as decimal(10,2)) as Avg_Rating,
    count(*) as NUM_of_Rating
FROM blinkit_grocery_data
where Outlet_Establishment_Year = 2020
GROUP BY Outlet_Identifier_0
ORDER BY Total_Sales DESC;

# all metrics outlet type
SELECT 
    Outlet_Type,
    CAST(SUM(Total_Sales) AS DECIMAL(10,2)) AS Total_Sales,
    CAST(avg(Total_Sales) as decimal(10,2) ) as Avg_Sales,
	CAST((SUM(Total_Sales) * 100.0 / SUM(SUM(Total_Sales)) OVER()) AS DECIMAL(10,2)) AS Sales_Percentage,
    CAST(avg(Rating) as decimal(10,2)) as Avg_Rating,
    count(*) as NUM_of_Rating
FROM blinkit_grocery_data
#where Outlet_Establishment_Year = 2020
GROUP BY Outlet_Type
ORDER BY Total_Sales DESC;































