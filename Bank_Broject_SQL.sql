use Bank_Project_DB;

select *from accounts;
select *from customers;
select *from complaints;
select *from digital_banking;
select *from loans;
select *from transactions;

Alter table accounts add foreign key(Customer_ID)references customers(Customer_ID);
Alter table complaints add foreign key(Customer_ID)references customers(Customer_ID);
Alter table digital_banking add foreign key(Customer_ID)references customers(Customer_ID);
Alter table loans add foreign key(Customer_ID)references customers(Customer_ID);
Alter table transactions add foreign key(Customer_ID)references customers(Customer_ID);

select count(*) as Total_Customers
from customers;

select count(*) as Total_accounts,
sum(Balance) as Total_Balance,
AVG(Balance) as Avg_Balance
from accounts;

select count(*) as Total_loans,
sum(Amount) as Total_Loans_Amount,
avg(Amount) as Avg_Loans_Amount
from loans;

select count(*) as Total_Transactions,
sum(Amount) as Total_Tx_Amount
from transactions;

select count(*) as Total_Complaints,
Avg(Resolution_Time_Days)as Avg_Resolution_Days
from complaints;

select count(*) as Total_Login_Count,count(*) as Total_Failed_Transactions
from digital_banking;

--اجمالي الارصدة وعدد الحسابات لكل نوع
select Account_Type,count(*) as Total_Accounts,sum(Balance) as Total_Balance
from accounts
group by Account_Type
order by Total_Balance Desc;

--تحديد اكثر المحافظات تسجيلا للشكاوي
select region ,COUNT(*)as Complaints_Count
from customers as c
join complaints as comp on c.Customer_ID=comp.Customer_ID
group by Region
order by Complaints_Count desc;

--توزيع اعداد وقيم القروض حسب شريحة العميل وحالة القرض
select segment,status,count(*) as Loans_Count,sum(Amount)as Total_Loans_Amount
from customers c
join loans l on c.Customer_ID=l.Customer_ID
group by Segment,Status
order by Segment,Total_Loans_Amount desc;

--بنحسب القروض حسب الفئه الوظيفيه بشرط الوظايف اللي بيعدي اجمالي قروضها 50000
select Job_Classification,count(*)as Loans_Count,sum(Amount)as Total_Amounts_Loans
from customers c join loans l on c.Customer_ID=l.Customer_ID
group  by Job_Classification
having sum(Amount) >50000
order by Total_Amounts_Loans desc

--تحديد المحافظات التي تتجاوز فيها القروض المتعثرة
select region ,count(*) as Defaulted_Loans_Count,
sum(Amount)as Total_Defaulted_Amount
from customers c join loans l on c.Customer_ID=l.Customer_ID
where Status='Defaulted'
group by Region
having sum(Amount)>1000000
order by Total_Defaulted_Amount desc;

--معرفة اكثر انواع الشكاوي تكرار ومتوسط حل كل نوع
select Category,count(*)as Complaint_Count,avg(Resolution_Time_Days) as Resolution_Time_Days
from complaints
group by Category
order by Complaint_Count desc;

--مقارنة حجم المعاملات لكل نوع قناة
select channel,type,count(*)as Tx_Count,sum(Amount)as Total_Tx_Amount
from transactions
group by channel,Type
order by Total_Tx_Amount desc;

--اعلي 5 عملاء من حيث اجمالي الارصدة
select top 5
c.Customer_ID,Full_Name,sum(Balance)as Total_Balance
from customers c join accounts a on c.Customer_ID=a.Customer_ID
group by c.Customer_ID,Full_Name
order by Total_Balance desc;

--معرفة العملاء الغير حاصلين علي قروض
select c.customer_ID,Full_Name,region,segment,Loan_ID
from customers c
left join loans l on c.Customer_ID=l.Customer_ID
where Loan_ID is null;

-- تصنيف الحسابات الي عالي ومتوسط ومنخفض لمعرفة عدد الحسابات في كل تصنيفة
select 
case
  when Balance<10000 then 'low Balance'
  when Balance between 10000 and 50000 then 'medium Balance'
  else 'High Balance'
 end as 'Balance_Tier',
 count(*) as Accounts_Count
from accounts
group by 
 case 
   when Balance<10000 then 'low Balance'
  when Balance between 10000 and 50000 then 'medium Balance'
  else 'High Balance'
 end
 order by Accounts_Count desc;

 --اهم الارقام  aggregations
 CREATE VIEW vw_Executive_KPIs AS
SELECT 
(SELECT COUNT(*) FROM customers) AS Total_Customers,
(SELECT AVG(Age) FROM customers) AS Avg_Customer_Age,
(SELECT COUNT(*) FROM accounts) AS Total_Accounts,
(SELECT SUM(Balance) FROM accounts) AS Total_Balance,
(SELECT MAX(Balance) FROM accounts) AS Max_Balance,
(SELECT MIN(Balance) FROM accounts) AS Min_Balance,
(SELECT COUNT(*) FROM loans) AS Total_Loans,
(SELECT SUM(Amount) FROM loans) AS Total_Loans_Amount,
(SELECT AVG(Amount) FROM loans) AS Avg_Loan_Amount,
(SELECT AVG(Tenure_Months) FROM loans) AS Avg_Loan_Tenure,
(SELECT COUNT(*) FROM transactions) AS Total_Transactions,
(SELECT SUM(Amount) FROM transactions) AS Total_Transactions_Volume,
(SELECT COUNT(*) FROM complaints) AS Total_Complaints,
(SELECT AVG(Resolution_Time_Days) FROM complaints) AS Avg_Resolution_Days;
GO

SELECT * FROM vw_Executive_KPIs;
GO

--عرض عدد الحسابات واجمالي ومتوسط الرصيد لكل شريحة
CREATE VIEW vw_Accounts_Summary AS
SELECT 
CASE 
WHEN Balance < 10000 THEN 'Low Balance'
WHEN Balance BETWEEN 10000 AND 50000 THEN 'Medium Balance'
ELSE 'High Balance'
END AS Balance_Tier,
COUNT(*) AS Accounts_Count,
SUM(Balance) AS Tier_Total_Balance,
AVG(Balance) AS Tier_Avg_Balance
FROM accounts
GROUP BY 
CASE 
WHEN Balance < 10000 THEN 'Low Balance'
WHEN Balance BETWEEN 10000 AND 50000 THEN 'Medium Balance'
ELSE 'High Balance'
END;
GO


SELECT * FROM vw_Accounts_Summary;
GO


-- توزيع اعداد وقيم ومتوسطات القروض حسب شريحة العميل وحالة القرض
CREATE VIEW vw_Loans_Risk_Analysis AS
SELECT 
c.Segment,
l.Status,
COUNT(*) AS Loans_Count,
SUM(l.Amount) AS Total_Amount,
AVG(l.Amount) AS Avg_Loan_Amount,
AVG(l.Tenure_Months) AS Avg_Tenure
FROM customers c
JOIN loans l ON c.Customer_ID = l.Customer_ID
GROUP BY c.Segment, l.Status;
GO

SELECT * FROM vw_Loans_Risk_Analysis;
GO

--اجمالي عدد عمليات الايداع ومجموعها واقل قيمة ليها
SELECT 
COUNT(*) AS Deposits_Count,
SUM(Amount) AS Deposits_Total,
MIN(Amount) AS Min_Deposit_Amount
FROM transactions
WHERE Type = 'Deposit';

--عدد وحجم المعاملات مع السنين
SELECT 
YEAR(Date) AS Transaction_Year,
COUNT(*) AS Transactions_Count,
SUM(Amount) AS Total_Volume
FROM transactions
GROUP BY YEAR(Date)
ORDER BY Transaction_Year;

--اجمالي ومتوسط معاملات التطبيق والعمليات الفاشلة ومرات تسجيل الدخول لكل عميل
SELECT 
SUM(App_Transactions) AS Total_App_Transactions,
SUM(Failed_Transactions) AS Total_Failed_Transactions,
AVG(App_Transactions) AS Avg_App_Transactions_Per_Customer,
AVG(Login_Count) AS Avg_Logins_Per_Customer
FROM digital_banking;

--حساب عدد العملا النشيطين والحسابات المفتوحة والارصدة شهر بشهر
CREATE OR ALTER VIEW vw_Monthly_Accounts_KPIs AS
SELECT 
    YEAR(Open_Date) AS Opening_Year,
    MONTH(Open_Date) AS Opening_Month_Number,
    DATENAME(MONTH, Open_Date) AS Opening_Month,
    COUNT(DISTINCT Customer_ID) AS Active_Customers_Count,
    COUNT(Account_ID) AS Opened_Accounts_Count,
    SUM(Balance) AS Monthly_Total_Balance,
    AVG(Balance) AS Monthly_Avg_Balance
FROM accounts
GROUP BY 
    YEAR(Open_Date), 
    MONTH(Open_Date), 
    DATENAME(MONTH, Open_Date);
GO

SELECT * FROM vw_Monthly_Accounts_KPIs
ORDER BY Opening_Year, Opening_Month_Number;
GO

--عدد وحجم المعاملات والايداعات والسحب شهر بشهر
CREATE OR ALTER VIEW vw_Monthly_Transactions_KPIs AS
SELECT 
    YEAR(Date) AS Transaction_Year,
    MONTH(Date) AS Transaction_Month_Number,
    DATENAME(MONTH, Date) AS Transaction_Month,
    COUNT(DISTINCT Customer_ID) AS Transacting_Customers,
    COUNT(Transaction_ID) AS Total_Transactions_Count,
    SUM(Amount) AS Total_Transactions_Volume,
    SUM(CASE WHEN Type = 'Deposit' THEN Amount ELSE 0 END) AS Deposits_Total,
    SUM(CASE WHEN Type = 'Withdrawal' THEN Amount ELSE 0 END) AS Withdrawals_Total
FROM transactions
GROUP BY 
    YEAR(Date), 
    MONTH(Date), 
    DATENAME(MONTH, Date);
GO


SELECT * FROM vw_Monthly_Transactions_KPIs
ORDER BY Transaction_Year, Transaction_Month_Number;
GO



   









