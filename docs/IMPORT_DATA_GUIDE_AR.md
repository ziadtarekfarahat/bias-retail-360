# دليل تحميل البيانات إلى SQL Server (عند توفر البرامج)

## ترتيب إنشاء القاعدة
1. افتح SSMS واتصل بالمثيل المحلي.
2. افتح `sql/01_create_database.sql` ثم Execute.
3. افتح `sql/02_create_tables.sql` ثم Execute.
4. تأكد أن قاعدة `BIAS_Retail360` والجداول الستة ظهرت في Object Explorer.

## استيراد ملفات CSV
استخدم SQL Server Import and Export Wizard من قائمة Start أو من SSMS عبر:
Database → Tasks → Import Data.

كرر العملية لكل ملف:
1. اختر Flat File Source وحدد ملف CSV من مجلد `data`.
2. فعّل خيار أن الصف الأول يحتوي أسماء الأعمدة.
3. استخدم الفاصلة كفاصل للحقول، وعلامة الاقتباس المزدوجة كمحدد نص عند الحاجة.
4. اختر SQL Server كوجهة وحدد قاعدة `BIAS_Retail360`.
5. اختر جدول الوجهة المطابق، ثم راجع Preview وColumn Mappings قبل التنفيذ.
6. لا تغيّر أسماء الأعمدة ولا تحول المفاتيح إلى نصوص.
7. حمّل الأبعاد أولًا ثم جداول الوقائع.

## ترتيب الملفات والوجهات

| الترتيب | ملف CSV | جدول SQL |
|---:|---|---|
| 1 | `dim_date.csv` | `dbo.DimDate` |
| 2 | `dim_branch.csv` | `dbo.DimBranch` |
| 3 | `dim_product.csv` | `dbo.DimProduct` |
| 4 | `dim_customer.csv` | `dbo.DimCustomer` |
| 5 | `fact_sales.csv` | `dbo.FactSales` |
| 6 | `fact_inventory_monthly.csv` | `dbo.FactInventoryMonthly` |

ملفات الوقائع لا تحتوي أعمدة الهوية `SalesLineKey` و`InventorySnapshotKey`؛ اترك SQL Server يولدهما ولا تضفهما إلى تعيين الأعمدة.

## بعد التحميل
1. شغّل `sql/03_create_views.sql`.
2. شغّل `sql/04_validation.sql`.
3. راجع النتائج: فحوص المعادلات والمفاتيح يجب أن تكون بلا استثناءات.
4. لا تبدأ Power BI قبل نجاح فحوص التحميل.

## ملاحظات استكشاف الأخطاء
- إذا منع حساب خدمة SQL Server قراءة ملف CSV، انقل الملفات إلى مجلد يمكن لحساب الخدمة الوصول إليه أو استخدم Import and Export Wizard من جلسة لها الصلاحيات اللازمة.
- راجع أنواع البيانات العشرية والتواريخ في شاشة Column Mappings.
- إذا كان الاستيراد فشل بسبب مفاتيح أجنبية، تأكد من تحميل الأبعاد أولًا.
- لا تستورد البيانات نفسها مرتين دون تفريغ جداول المشروع، حتى لا تتكرر الصفوف أو تصطدم قيود التفرد.
