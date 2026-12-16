CREATE DATABASE education_center;

SELECT current_database(), current_user;

проверим, пустая ли база
SELECT schema_name
FROM information_schema.schemata
WHERE schema_name = 'education';

SELECT * FROM education.discounts;



01 Новогодняя рассылка
Подготовьте два списка получателей: студентов из Москвы и Еревана и студентов в
возрасте от 18 до 25 лет включительно. В оба списка включайте только студентов с
указанной электронной почтой.
Сформируйте общий список, в котором каждый получатель встречается один раз. Затем
подготовьте вариант, сохраняющий все попадания в обе рассылки, и объясните разницу.
Укажите ID студента, имя, фамилию, город, возраст и email.

SELECT * FROM education.students;

1-ый списко по Москве и Еревану с email
SELECT 
	student_id,
	first_name,
	last_name,
	city,
	age,
	email
FROM education.students
WHERE city IN ('Moscow', 'Yerevan')
	AND email IS NOT NULL;

2-ой список по возрасту от 18 до 25 с email
SELECT 
	student_id,
	first_name,
	last_name,
	city,
	age,
	email
FROM education.students
WHERE age BETWEEN 18 AND 25;

объединяем результат и убираем дубликаты
SELECT 
	student_id,
	first_name,
	last_name,
	city,
	age,
	email
FROM education.students
WHERE city IN ('Moscow', 'Yerevan')
	AND email IS NOT NULL
UNION
SELECT 
	student_id,
	first_name,
	last_name,
	city,
	age,
	email
FROM education.students
WHERE age BETWEEN 18 AND 25;

объединяем результат и сохраняем дубликаты
SELECT 
	student_id,
	first_name,
	last_name,
	city,
	age,
	email
FROM education.students
WHERE city IN ('Moscow', 'Yerevan')
	AND email IS NOT NULL
UNION ALL 
SELECT 
	student_id,
	first_name,
	last_name,
	city,
	age,
	email
FROM education.students
WHERE age BETWEEN 18 AND 25;


-- - UNION Объединяет выборки и удаляет дубликаты
-- - UNION ALL Объединяет выборки и сохраняет дубликаты


02 Учебные карточки студентов
Подготовьте карточки студентов, которые продолжают обучение на курсах стоимостью от
30 000 рублей. Для каждой записи укажите имя и фамилию студента и преподавателя,
название курса, стоимость, длительность, стоимость академического часа, дату
регистрации и статус обучения.
Добавьте тип курса: Short — менее 40 часов; Standard — от 40 до 79 часов; Intensive — от 80
часов. Стоимость часа округлите до двух знаков после запятой.

SELECT * FROM education.students;
SELECT * FROM education.payments;
SELECT * FROM education.courses;
SELECT * FROM education.enrollments;
SELECT * FROM education.teachers;

SELECT
	s.first_name,
	s.last_name,
	t.first_name AS teacher_first_name,
	t.last_name AS teacher_last_name,
	e.enrollment_date,
	e.status,
	c.title,
	c.price,
	c.duration, 
	ROUND (c.price::numeric / c.duration, 2) AS price_per_hour, 

CASE
	WHEN c.duration < 40 THEN 'Short'
	WHEN c.duration BETWEEN 40 AND 79 THEN 'Standard'
	WHEN c.duration >= 80 THEN 'Intensive'
END AS course_type

FROM education.students s

INNER JOIN education.enrollments e
ON s.student_id = e.student_id

INNER JOIN education.courses c
ON e.course_id = c.course_id

INNER JOIN education.teachers t
ON c.teacher_id = t.teacher_id

WHERE e.status = 'active'
AND c.price >= 30000;


03 Поиск потенциальных клиентов
Сформируйте список всех студентов и их записей на курсы. Для каждой записи укажите
статус: Not enrolled — студент никогда не записывался на курсы; Studying — продолжает
обучение; Graduated — завершил обучение; Cancelled — отменил запись.
Подготовьте два отдельных списка: студентов, которые никогда не записывались на курсы,
и студентов, у которых есть отменённые записи.
SELECT * FROM education.students;
SELECT * FROM education.payments;
SELECT * FROM education.courses;
SELECT * FROM education.enrollments;
SELECT * FROM education.teachers;

SELECT
	s.student_id,
	s.first_name,
	s.last_name,
	e.status,
CASE 
	WHEN e.student_id IS NULL THEN 'Not enrolled'
	WHEN e.status = 'active' THEN 'Studying'
	WHEN e.status = 'completed' THEN 'Graduated'
	WHEN e.status = 'cancelled' THEN 'Cancelled'
END AS student_status

FROM education.students s

LEFT JOIN education.enrollments e
ON s.student_id = e.student_id;



SELECT
	s.student_id,
	s.first_name,
	s.last_name,
	e.status,
CASE 
	WHEN e.student_id IS NULL THEN 'Not enrolled'
	WHEN e.status = 'active' THEN 'Studying'
	WHEN e.status = 'completed' THEN 'Graduated'
	WHEN e.status = 'cancelled' THEN 'Cancelled'
END AS student_status

FROM education.students s

LEFT JOIN education.enrollments e
ON s.student_id = e.student_id

WHERE e.student_id IS NULL


SELECT
	s.student_id,
	s.first_name,
	s.last_name,
	e.status

FROM education.students s

INNER JOIN education.enrollments e
ON s.student_id = e.student_id

WHERE e.status = 'cancelled';


04 Востребованность курсов
Подготовьте список всех курсов и студентов, которые сейчас на них обучаются. Укажите
название и стоимость курса, ID записи, имя и фамилию студента и статус обучения.
Если на курсе нет активных студентов, курс всё равно должен присутствовать в отчёте, а
сведения о студенте и записи должны отсутствовать. Отдельно выведите курсы, на
которых сейчас никто не обучается.
SELECT * FROM education.students;
SELECT * FROM education.payments;
SELECT * FROM education.courses;
SELECT * FROM education.enrollments;
SELECT * FROM education.teachers;

SELECT
	c.title,
	c.price,
	e.enrollment_id,
	s.first_name,
	s.last_name,
	e.status

FROM education.courses c

LEFT JOIN education.enrollments e
	ON c.course_id = e.course_id
	AND e.status = 'active'
	
LEFT JOIN education.students s
	ON e.student_id = s.student_id;


SELECT
	c.title,
	c.price,
	e.enrollment_id,
	s.first_name,
	s.last_name,
	e.status

FROM education.courses c

LEFT JOIN education.enrollments e
	ON c.course_id = e.course_id
	AND e.status = 'active'
	
LEFT JOIN education.students s
	ON e.student_id = s.student_id

WHERE e.status IS NULL;
	
	
05 Сверка учебных и финансовых данных
Учебный отдел предоставил записи с ID от 1 до 12 включительно, финансовый — платежи
по записям с ID от 5 до 16 включительно. Сопоставьте обе выгрузки, сохранив все записи из
каждой.
Укажите ID регистрации из обеих выгрузок, ID студента и курса из учебной выгрузки, сумму
и дату платежа. Присвойте статус: Matched — присутствует в обеих выгрузках; Enrollment
only — только в учебной; Payment only — только в финансовой. Отдельно покажите
расхождения.
SELECT * FROM education.students;
SELECT * FROM education.payments;
SELECT * FROM education.courses;
SELECT * FROM education.enrollments;
SELECT * FROM education.teachers;

SELECT 
	e.enrollment_id,
	e.student_id,
	e.course_id,
	p.enrollment_id,
	p.amount,
	p.payment_date

FROM (
	SELECT *
	FROM education.enrollments
	WHERE enrollment_id BETWEEN 1 AND 12
) e
	
FULL JOIN (
	SELECT *
	FROM education.payments
	WHERE enrollment_id BETWEEN 5 AND 16
) p
	ON e.enrollment_id = p.enrollment_id
	
	
Присвойте статус: Matched — присутствует в обеих выгрузках; Enrollment
only — только в учебной; Payment only — только в финансовой.	
	SELECT 
	e.enrollment_id,
	e.student_id,
	e.course_id,
	p.enrollment_id,
	p.amount,
	p.payment_date,
	
CASE 
	WHEN e.enrollment_id IS NOT NULL 
	AND p.enrollment_id IS NOT NULL 
	THEN 'Matched'
	WHEN e.enrollment_id IS NOT NULL 
	THEN 'Enrollment only'
	WHEN p.enrollment_id IS NOT NULL 
	THEN 'Payment only'
END AS match_status

FROM (
	SELECT *
	FROM education.enrollments
	WHERE enrollment_id BETWEEN 1 AND 12
) e
	
FULL JOIN (
	SELECT *
	FROM education.payments
	WHERE enrollment_id BETWEEN 5 AND 16
) p
	ON e.enrollment_id = p.enrollment_id
	
Отдельно покажите расхождения.	
1. Enrollment only — запись есть в учебной таблице enrollments, но платежа для неё нет в payments.
2. Payment only — платёж есть в payments, но соответствующей записи в enrollments нет.
SELECT 
	e.enrollment_id,
	e.student_id,
	e.course_id,
	p.enrollment_id,
	p.amount,
	p.payment_date,
	
CASE 
	WHEN e.enrollment_id IS NOT NULL 
	AND p.enrollment_id IS NOT NULL 
	THEN 'Matched'
	WHEN e.enrollment_id IS NOT NULL 
	THEN 'Enrollment only'
	WHEN p.enrollment_id IS NOT NULL 
	THEN 'Payment only'
END AS match_status

FROM (
	SELECT *
	FROM education.enrollments
	WHERE enrollment_id BETWEEN 1 AND 12
) e
	
FULL JOIN (
	SELECT *
	FROM education.payments
	WHERE enrollment_id BETWEEN 5 AND 16
) p
	ON e.enrollment_id = p.enrollment_id
	
WHERE e.enrollment_id IS NULL
OR p.enrollment_id IS NULL;


06 Конструктор специальных предложений
Сформируйте все возможные предложения по курсам с имеющимися скидками. Укажите
название и уровень курса, исходную цену, название и процент скидки, сумму экономии,
итоговую цену и стоимость академического часа после скидки.
Оставьте предложения с исходной ценой от 30 000 рублей, итоговой ценой не выше 35 000
рублей, экономией от 7 000 рублей и скидкой не более 25%. Исключите курсы уровня
Advanced. Денежные значения округлите до двух знаков. Отсортируйте по возрастанию
итоговой цены, затем по убыванию экономии.
SELECT * FROM education.students;
SELECT * FROM education.payments;
SELECT * FROM education.courses;
SELECT * FROM education.enrollments;
SELECT * FROM education.teachers;
SELECT * FROM education.discounts;

1. Сумма экономии:
     c.price * d.percent / 100.0
2. Итоговая цена:
     c.price - (c.price * d.percent / 100.0)
3. Стоимость академического часа после скидки:
     итоговая цена / c.duration

SELECT *
FROM (
	SELECT
	    c.title,
	    c.difficulty,
	    c.price,
	    c.duration,
	    d.title AS discount_title,
	    d.PERCENT,
	    round(c.price * d.percent / 100.0, 2) AS saving,
	    round(c.price - (c.price * d.percent / 100.0), 2) AS final_price,
	    round((c.price - (c.price * d.percent / 100.0)) / c.duration, 2) AS price_per_hour
	FROM education.courses c
	CROSS JOIN education.discounts d
) AS offers

WHERE offers.price >= 30000
	AND offers.percent <= 25
	AND offers.saving >= 7000
	AND offers.final_price <= 35000
 	AND offers.difficulty <> 'Advanced'

 ORDER BY offers.final_price ASC,
 		  offers.saving DESC;

 
 
07 Организационная структура
Подготовьте список всех сотрудников, включая директора и сотрудников без
подразделения. Укажите имя, фамилию, должность, подразделение, имена и фамилии
непосредственного и вышестоящего руководителей, зарплату сотрудника и его
непосредственного руководителя, а также разницу зарплат.
Определите уровень: 1 — руководителя нет; 2 — есть только непосредственный
руководитель; 3 — есть также вышестоящий руководитель.
SELECT * FROM education.students;
SELECT * FROM education.payments;
SELECT * FROM education.courses;
SELECT * FROM education.enrollments;
SELECT * FROM education.teachers;
SELECT * FROM education.discounts;
SELECT * FROM education.departments;

SELECT 
t.teacher_id,
t.first_name,
t.last_name,
t.job_title,
d.department_name,
t.salary,
m.first_name AS manager_first_name,
m.last_name AS manager_last_name,
m.salary AS manager_salary,
abs(m.salary - t.salary) AS salary_difference,
boss.first_name AS boss_first_name,
boss.last_name AS boss_last_name,

CASE
	WHEN m.teacher_id IS NULL THEN 1
	WHEN m.teacher_id IS NOT NULL 
		AND boss.teacher_id IS NULL THEN 2
	WHEN m.teacher_id IS NOT NULL 
		AND boss.teacher_id IS NOT NULL THEN 3
END AS hierarchy_level

FROM education.teachers t

LEFT JOIN education.departments d
ON t.department_id = d.department_id
LEFT JOIN education.teachers m
ON t.manager_id = m.teacher_id
LEFT JOIN education.teachers boss
ON m.manager_id = boss.teacher_id;



08 Формирование учебных групп
Для совместной подготовки сформируйте уникальные пары студентов, которые активно
обучаются на одном курсе, живут в разных городах и отличаются по возрасту не более чем
на 15 лет.
Укажите название курса, ID, имя, фамилию и город каждого студента, а также разницу в
возрасте. Студент не может образовывать пару с самим собой. Пары A–B и B–A считаются
одной парой.

SELECT
    e1.student_id AS student_1,
    e2.student_id AS student_2,
    e1.course_id,
    s1.first_name,
	s1.last_name,
	s1.city,
	s2.first_name,
	s2.last_name,
	s2.city
FROM education.enrollments e1
INNER JOIN education.enrollments e2
    ON e1.course_id = e2.course_id
INNER JOIN education.students s1
    ON e1.student_id = s1.student_id
INNER JOIN education.students s2
    ON e2.student_id = s2.student_id
WHERE e1.status = 'active'
  AND e2.status = 'active'
  AND e1.student_id < e2.student_id
  AND s1.city <> s2.city
  AND ABS(s1.age - s2.age) <= 15;

--e1.student_id < e2.student_id
--- студент не соединяется сам с собой;
--- пара A–B не дублируется как B–A.

09 Финансовый контроль
Найдите действующие записи на курсы, по которым ещё не поступило ни одного платежа.
Укажите имя и фамилию студента, email, курс, имя и фамилию преподавателя, стоимость
курса, дату регистрации, статус и сумму задолженности.
Установите приоритет обращения: Low — задолженность менее 30 000 рублей; Medium —
от 30 000 до 49 999 рублей; High — от 50 000 рублей. Отсортируйте список по убыванию
задолженности. Частично оплаченные курсы не рассматривайте.
SELECT * FROM education.students;
SELECT * FROM education.payments;
SELECT * FROM education.courses;
SELECT * FROM education.enrollments;
SELECT * FROM education.teachers;
SELECT * FROM education.discounts;
SELECT * FROM education.departments;


SELECT 
	e.enrollment_id,
	e.student_id,
	s.first_name,
	s.last_name,
	s.email,
	c.title AS course_title,
	t.first_name AS teacher_first_name,
	t.last_name AS teacher_last_name,
	e.enrollment_date,
	e.status,
	c.price AS debt_amount,
CASE
    WHEN c.price < 30000 THEN 'Low'
    WHEN c.price BETWEEN 30000 AND 49999 THEN 'Medium'
    WHEN c.price >= 50000 THEN 'High'
END AS priority

FROM education.enrollments e

LEFT JOIN education.payments p
	ON e.enrollment_id = p.enrollment_id
LEFT JOIN education.students s
	ON s.student_id = e.student_id
LEFT JOIN education.courses c
	ON c.course_id = e.course_id
LEFT JOIN education.teachers t
	ON t.teacher_id = c.teacher_id
	
WHERE e.status = 'active'
	AND p.payment_id IS NULL

ORDER BY debt_amount DESC;
