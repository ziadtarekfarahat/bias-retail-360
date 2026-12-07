# BIAS | RETAIL 360 — بداية المشروع

## هدف المشروع
بناء نموذج ذكاء أعمال لشركة تجزئة افتراضية، من البيانات الخام إلى قاعدة بيانات SQL ولوحات Power BI ومؤشرات الإدارة والتحليل المالي.

**تنبيه:** كل البيانات مولّدة اصطناعيًا لأغراض التدريب وعرض المهارات. لا تمثل شركة أو أشخاصًا أو معاملات حقيقية.

## محتويات الحزمة
- `data/`: ستة ملفات CSV للبيانات الاصطناعية.
- `python/generate_data.py`: مولّد البيانات.
- `sql/`: إنشاء قاعدة البيانات والجداول والعروض وفحوص الجودة.
- `powerbi/`: مقاييس DAX وسمة التصميم.
- `docs/`: قاموس البيانات، أدلة الاستيراد، دراسة الحالة، وتعليمات التحليل المالي.
- `portfolio/`: وصف المشروع والخدمات ونصوص معرض الأعمال والتواصل مع العملاء.
- `BIAS_RETAIL_360_Executive_Workbook.xlsx`: مصنف Excel التنفيذي، ويتضمن التحليل المالي وميزانية تخطيطية توضيحية وسيناريوهات FY2026.
- `demo_dashboard.html`: معاينة تفاعلية تعمل محليًا دون اتصال.

## حجم البيانات
- 15 فرعًا.
- 500 منتج.
- 8,000 عميل افتراضي.
- 1,096 يومًا من 2023-01-01 إلى 2025-12-31.
- 99,606 سطر بيع.
- 270,000 لقطة مخزون شهرية.

الأعداد الفعلية موجودة في `data/manifest.csv`.

## المتطلبات عند تنفيذ قاعدة SQL وPower BI
- Windows 11.
- SQL Server Developer للاستخدام في التطوير والاختبار فقط.
- SQL Server Management Studio (SSMS).
- Power BI Desktop.
- Python 3.13 أو إصدار متوافق أحدث.

روابط البرامج الرسمية موجودة في النسخة الكاملة من هذا الدليل وفي ملفات التوثيق. يمكن فتح `demo_dashboard.html` وملف Excel دون تثبيت أدوات SQL أو Power BI.

## Financial Intelligence 2.1
يتضمن المصنف أوراق `Financial_Assumptions` و`Financial_Intelligence` و`Financial_Dashboard` و`Financial_Scenarios` و`Finance_Data_Checks`. راجع `docs/FINANCIAL_INTELLIGENCE_2_0_AR.md` قبل تفسير النتائج. المصروفات التشغيلية والميزانية والسيناريوهات افتراضات توضيحية؛ ليست أرقامًا فعلية من عميل.


## الإصدار 2.2 — Customer Intelligence

أضيفت أوراق Customer Intelligence التالية إلى ملف Excel:
- Customer_Dashboard
- Customer_RFM
- Customer_Cohorts
- Customer_Segment_Analysis
- Customer_Channel_Analysis
- Customer_Monthly_Activity
- Customer_Data_Checks
- Customer_Guide_AR

كما أضيفت:
- `data/customer_rfm_snapshot.csv`
- `data/customer_cohort_retention.csv`
- `data/customer_monthly_activity.csv`
- `sql/05_customer_intelligence.sql`
- `powerbi/Customer_Intelligence_2_0_Measures.dax`
- `docs/CUSTOMER_INTELLIGENCE_2_0_AR.md`
- `portfolio/CUSTOMER_INTELLIGENCE_CASE_STUDY_AR.md`
- `portfolio/CUSTOMER_INTELLIGENCE_CASE_STUDY_EN.md`
- `customer_intelligence_preview.html`

كل بيانات العملاء والمعاملات اصطناعية. علامة عدم النشاط 90 يومًا ليست Churn مؤكدًا، ومجمل الربح التاريخي للعميل ليس CLV تنبؤيًا.
