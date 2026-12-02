## Task 6 - Reading the Plan

**التوقع** توقعت `Top` و`Sort` و`Scan` و`Nested Loops` او `Hash Match` و`Filter` ظهر `Nested Loops` ودخل شرط `WHERE` في `Scan` ظهر ايضا `Seek` وعقدتا `Compute Scalar` وتحذير `Sort Spill`

**القياس** رجع الاستعلام 15 صف وقت التنفيذ 235 ms للمعالج و359 ms اجمالي وقت الترجمة 0 ms للمعالج و2 ms اجمالي مجموع القرايات المنطقية 10637

| الجدول | عدد المسح | من الذاكرة | من القرص | قراية مسبقة |
|---|---:|---:|---:|---:|
| `Invoices` | 1 | 10466 | 3 | 10462 |
| `StudentProfiles` | 0 | 171 | 1 | 8 |
| `Worktable` | 0 | 0 | 0 | 42 |

عدادات `LOB` و`Page server` كلها صفر

![احصايات IO وTIME](screenshots/task06/06_statistics_io_time.png)

![خطة التنفيذ الفعلية](screenshots/task06/06_actual_plan.png)

| المشغل | دوره والنتيجة | الصورة |
|---|---|---|
| `Clustered Index Scan` | قرا 700000 فاتورة وطبق `WHERE` داخل `Predicate` خرج 401623 صف مقابل 205394 متوقع تكلفته التقديرية 33% | [الخصايص](screenshots/task06/06_props_clustered_index_scan.png) |
| `Compute Scalar` | حسب المبلغ المتبقي `Expr1002` قبل الترتيب | [الخصايص](screenshots/task06/06_props_compute_scalar_remaining.png) |
| `Sort` | رتب المتبقي تنازليا خرج 39 صف مقابل 15 متوقع تكلفته 67% لم تكف ذاكرة 31736 KB فظهر `spill` مستوى 1 وكتب وقرا 2641 صفحة في `tempdb` | [الخصايص](screenshots/task06/06_props_sort.png) |
| `Nested Loops` | مرر `StudentId` لبحث الطالب لكل فاتورة يناسب عدد الصفوف الصغير المطلوب واخرج 15 صف | [الخصايص](screenshots/task06/06_props_nested_loops.png) |
| `Clustered Index Seek` | بحث في `PK_StudentProfiles` عن الطالب رجع صف واحد لكل بحث في 15 عملية | [الخصايص](screenshots/task06/06_props_clustered_index_seek.png) |
| `Top` | اخذ اول 15 صف حسب `Top Expression` | [الخصايص](screenshots/task06/06_props_top.png) |
| `Compute Scalar` | حسب `Urgent` او `Normal` في `Expr1003` بعد اختيار اول 15 صف | [الخصايص](screenshots/task06/06_props_compute_scalar_urgency.png) |

**الخصائص** `Physical` طريقة التنفيذ و`Logical` العمل المطلوب `Actual` قياس و`Estimated` توقع `Rows Read` قبل التصفية و`Rows` بعدها `Row` تنفيذ صف بصف و`Row Size` حجم الصف و`Node ID` رقم المشغل `Executions` عدد مرات التشغيل و`Rebinds` اعادة الفتح بقيم جديدة و`Rewinds` اعادة القراية بنفس القيم `Operator Cost` تكلفة المشغل و`Subtree Cost` تكلفته مع فروعه

`Object` الفهرس و`Ordered` ترتيب القراية و`Output List` الاعمدة الخارجة `Defined Values` التعبيرات المحسوبة و`Outer References` قيم الفرع الخارجي `Seek Predicates` مفاتيح البحث و`Order By` مفتاح الترتيب اقتراح فهرس `DueAtUtc` له اثر تقديري 29.3734%

## Task 7 - Make It Faster

| البند | سبب البط والتعديل | القرايات المنطقية قبل | القرايات المنطقية بعد | الخطة |
|---|---|---:|---:|---|
| 7.1 | استخدام `YEAR` و`MONTH` على العمود سبب Scan نطاق مارس استخدم Seek | 4623 | 77 | [قبل](screenshots/task07/7.1_before.png) / [بعد](screenshots/task07/7.1_after.png) |
| 7.2 | حساب `DATEDIFF` لكل صف سبب Scan المقارنة مع بداية اليوم قبل 30 يوما استخدمت Seek | 1871 | 79 | [قبل](screenshots/task07/7.2_before.png) / [بعد](screenshots/task07/7.2_after.png) |
| 7.3 | استخدام `LEFT` على العمود سبب Scan البحث ب `LIKE N'Abd%'` استخدم Seek | 5684 | 204 | [قبل](screenshots/task07/7.3_before.png) / [بعد](screenshots/task07/7.3_after.png) |
| 7.4 | الحساب `Id + 1` سبب Scan مع Key Lookup المقارنة ب `Id = 50000` استخدمت Seek على المفتاح | 127092 | 4 | [قبل](screenshots/task07/7.4_before.png) / [بعد](screenshots/task07/7.4_after.png) |
| 7.5 | النص `NVARCHAR` سبب تحذير تحويل ضمني وScan مطابقة نوع العمود `VARCHAR` استخدمت Seek | 3254 | 3 | [قبل](screenshots/task07/7.5_before.png) / [بعد](screenshots/task07/7.5_after.png) |
| 7.6 | ترتيب `CI` يتجاهل حالة الحروف حذف `UPPER` حول Scan الى Seek على فهرس البريد | 4626 | 3 | [قبل](screenshots/task07/7.6_before.png) / [بعد](screenshots/task07/7.6_after.png) |
| 7.7 | شرط `OR` لقيمة اختيارية سبب Scan `OPTION (RECOMPILE)` استخدم Seek عند البحث عن `Hassan` | 5684 | 189 | [قبل](screenshots/task07/7.7_before.png) / [بعد](screenshots/task07/7.7_after.png) |
| 7.8 | استخدام `ISNULL` على تاريخ الدفع سبب Scan القيمة البديلة اصغر من الحد فالمقارنة المباشرة استخدمت Seek | 1871 | 79 | [قبل](screenshots/task07/7.8_before.png) / [بعد](screenshots/task07/7.8_after.png) |

النسختان نفس الصفوف في كل بند اختبرت 7.5 على فاتورة موجودة و7.7 مع قيمة `NULL`

## Task 8 - Sort Spill

**قبل** سجلت احصايات `ReviewFlag` صف واحد بعد تعديل البيانات صار العدد 300000 صف بقي التقدير القديم بسبب `NORECOMPUTE` فكتب `Sort` 1421 صفحة وقرا 1421 صفحة من `tempdb`

**المستوى 2** يعني ان دمج اجزا الترتيب احتاج اكثر من مرور القراية والكتابة الاضافية تزيد شغل الترتيب [توثيق SQL Server](https://learn.microsoft.com/en-us/sql/relational-databases/event-classes/sort-warnings-event-class)

**بعد** مع `UPDATE STATISTICS ... WITH FULLSCAN` صار التقدير 300000 صف نفس الاستعلام رجع نفس الصفوف واختفى تحذير `Sort Spill`

![تحذير Sort Spill](screenshots/task08/08_spill_warning.png)

![الخطة بعد تحديث الاحصايات](screenshots/task08/08_fixed_no_warning.png)

## Task 9 - One of Each

**`BatchCode`** بدون فهرس قرا `Clustered Index Scan` مليون صف ثم جمع `Hash Match (Aggregate)` القيم في جدول hash واخرج كل قيمة مرة واحدة النتيجة 80 قيمة

**`Stream Aggregate`** يحتاج صفوف مرتبة حسب `BatchCode` يمر عليها ويخرج قيمة واحدة لكل مجموعة متتالية بذاكرة اقل فهرس يبدا ب `BatchCode` يوفر هذا الترتيب الخطة الحالية لا تقرا الصفوف بهذا الترتيب

**`ChargeId`** مفتاح اساسي وفريد رجع `Clustered Index Scan` المليون قيمة مباشرة بدون مشغل لازالة التكرار

![خطة DISTINCT على BatchCode](screenshots/task09/09_distinct_no_index.png)

![خطة DISTINCT على ChargeId](screenshots/task09/09_distinct_unique_column.png)

## Task 10 - The CTO's Question

- **`INT` او `BIGINT`** اذا قاعدة واحدة تولد المعرفات `INT` حجمه 4 بايت و`BIGINT` حجمه 8 بايت استخدم `BIGINT` اذا كنت اتوقع تجاوز سعة `INT` المفاتيح اصغر والفهارس اخف القيم المتزايدة تقلل تجزية الفهرس العنقودي
- **`GUID`** اذا اكثر من نظام يحتاج يولد المعرفات بشكل مستقل قبل دمج البيانات حجمه 16 بايت ويكبر حجم الفهارس القيم العشوايية قد تزيد تجزية الفهرس اذا كان هو المفتاح العنقودي

