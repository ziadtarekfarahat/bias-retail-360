# بناء تقرير Power BI — دليل التنفيذ

## الاتصال
1. افتح Power BI Desktop.
2. اختر Get Data → SQL Server.
3. Server: `localhost` أو اسم المثيل الذي أنشأته.
4. Database: `BIAS_Retail360`.
5. اختر الجداول: DimDate, DimBranch, DimProduct, DimCustomer, FactSales, FactInventoryMonthly.
6. اختر Import في البداية، ثم Load.

## العلاقات
أنشئ العلاقات الستة الموضحة في `powerbi_model_guide.md`. جميعها One-to-Many، والتصفية Single direction من الأبعاد إلى الوقائع. لا تربط FactSales مباشرة بـ FactInventoryMonthly.

## المقاييس
افتح `powerbi/Starter_Measures.dax` وانسخ المقاييس إلى Model view أو Report view باستخدام New Measure. أنشئ المقاييس بالتتابع؛ بعض المقاييس تعتمد على مقاييس سابقة.

## تصميم الصفحات
### 1. Executive Overview
- Cards: Net Sales, Gross Profit, Gross Margin %, Orders, Average Order Value.
- Line chart: Net Sales by YearMonth.
- Bar chart: Net Sales by Branch.
- Slicers: Year, Region, Sales Channel.

### 2. Sales Performance
- Trend by month.
- Net Sales by Category.
- Net Sales by Channel.
- Discount Rate and Gross Margin.
- Orders and Units Sold.

### 3. Branch Performance
- Ranking by Net Sales.
- Branch margin comparison.
- City and Region slicers.
- Branch detail table.

### 4. Customer Analytics
- Net Sales by Customer Segment.
- Active Customers.
- Sales per Customer.
- Acquisition Channel distribution.

### 5. Inventory Health
- Current Stock Value and Units.
- Low Stock and Out of Stock combinations.
- Low Stock by Branch and Category.
- Use latest snapshot measures from the DAX file.

## الحفظ والتوثيق
احفظ الملف باسم `BIAS_Retail360.pbix`. التقط صورًا للصفحات الخمس، وسجل نسخة من تعريفات KPI ومصدر البيانات. لا تنشر بيانات العملاء على الويب.
