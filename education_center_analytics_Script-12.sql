Спрос, аудитория и оплаты
01 Анализ востребованности курсов
Для каждого курса определите следующие показатели.
course_title Название курса
total_enrollments Количество записей на курс
active_students Количество продолжающих обучение
completed_students Количество завершивших обучение
cancelled_enrollments Количество отменённых записей
cancellation_rate Процент отменённых записей от всех записей курса
Включите все курсы, даже без записей. Для них процент отмен равен 0%. Отсортируйте по
убыванию количества записей.

SELECT * FROM education.students;
SELECT * FROM education.payments;
SELECT * FROM education.courses;
SELECT * FROM education.enrollments;
SELECT * FROM education.teachers;
SELECT * FROM education.discounts;
SELECT * FROM education.departments;

SELECT 
	c.title AS course_title,
	COUNT (e.enrollment_id) AS total_enrollments,
	SUM (
	CASE 
		WHEN e.status = 'active' THEN 1
		ELSE 0
	END
	) AS active_students,
	SUM (
	CASE 
		WHEN e.status = 'completed' THEN 1
		ELSE 0
	END
	) AS completed_students,
	SUM (
	CASE 
		WHEN e.status = 'cancelled' THEN 1
		ELSE 0
	END
	) AS cancelled_enrollments,
	ROUND(
		COALESCE
			(SUM(CASE WHEN e.status = 'cancelled' THEN 1 END)::numeric 
			/ NULLIF(COUNT(e.enrollment_id), 0) * 100, 
			0
		),
		2
	) AS cancellation_rate
	
FROM education.courses c

LEFT JOIN education.enrollments e
ON c.course_id = e.course_id 

GROUP BY c.course_id, c.title

ORDER BY total_enrollments DESC;



02 Анализ студенческой аудитории
Для каждого города подготовьте отчёт.
city Город
students_count Количество студентов
average_age Средний возраст
youngest_age Возраст самого младшего студента
oldest_age Возраст самого старшего студента
young_students_percent Процент студентов младше 25 лет
email_coverage Процент студентов, указавших электронную почту
Оставьте города, в которых зарегистрировано не менее трёх студентов. Средний возраст
округлите до двух знаков.
SELECT * FROM education.students;
SELECT * FROM education.payments;
SELECT * FROM education.courses;
SELECT * FROM education.enrollments;
SELECT * FROM education.teachers;
SELECT * FROM education.discounts;
SELECT * FROM education.departments;


SELECT
	s.city,
	COUNT (s.student_id) AS students_count,
	ROUND(AVG(s.age), 2) AS average_age,
	min(s.age) AS youngest_age,
	max(s.age) AS oldest_age,
	ROUND (
		SUM (
			CASE
				WHEN s.age < 25 THEN 1
				ELSE 0
			END
		)::numeric / COUNT(s.student_id) * 100,
		2
	) AS young_students_percent,
	ROUND (
		SUM (
			CASE
				WHEN s.email IS NOT NULL THEN 1
				ELSE 0
			END		
		)::numeric / COUNT (s.student_id) * 100,
		2
	) AS email_coverage

FROM education.students s

GROUP BY s.city

HAVING count(s.student_id) >= 3;



03 Финансовый контроль и задолженности
Для каждой неотменённой записи на курс определите:
enrollment_id Идентификатор записи
student_name / course_title ФИО студента и название курса
course_price / payments_count Стоимость курса и количество платежей
paid_amount / debt Сумма платежей и остаток задолженности
paid_percent / payment_status Процент оплаты и статус оплаты
Статусы: Not paid — платежей нет; Partially paid — оплата частичная; Fully paid — полная;
Overpaid — оплата выше стоимости. Задолженность не может быть отрицательной. Каждая
запись на курс должна отображаться один раз. Отдельно выведите записи с долгом более 20
000 рублей.

SELECT * FROM education.students;
SELECT * FROM education.payments;
SELECT * FROM education.courses;
SELECT * FROM education.enrollments;
SELECT * FROM education.teachers;
SELECT * FROM education.discounts;
SELECT * FROM education.departments;


SELECT
	e.enrollment_id,
	s.first_name,
	s.last_name,
	c.title,
	c.price AS course_price,
	count (
		CASE 
			WHEN p.payment_id IS NOT NULL THEN 1
			ELSE NULL
		END
	) AS payments_count,
	COALESCE(SUM(p.amount), 0) AS paid_amount,
	GREATEST(
		c.price - COALESCE(SUM(p.amount), 0), 
		0
	) AS debt,
	ROUND (
		COALESCE(
		SUM(p.amount), 0)::NUMERIC
		/ NULLIF(c.price, 0) * 100,
		2
	) AS paid_percent,
	CASE 
		WHEN COUNT(p.payment_id) = 0 THEN 'Not paid'
		WHEN COALESCE(sum(p.amount),0) > c.price THEN 'Overpaid'
		WHEN COALESCE(sum(p.amount),0) = c.price THEN 'Fully paid'
		ELSE 'Partially paid'
	END AS payment_status
	
FROM education.enrollments e

INNER JOIN education.students s
	ON e.student_id= s.student_id
	
LEFT JOIN education.courses c
	ON e.course_id = c.course_id 
	
LEFT JOIN education.payments p
	ON e.enrollment_id = p.enrollment_id 
	
WHERE e.status <> 'cancelled'

GROUP BY 
	e.enrollment_id,
	s.first_name,
	s.last_name,
	c.title,
	c.price

HAVING GREATEST(
		c.price - COALESCE(SUM(p.amount), 0),
		0
	) > 20000
	

	
	

Сотрудники и платежи
04 Анализ заработных плат
Для каждого сотрудника, закреплённого за подразделением, определите:
employee_name / job_title Имя и фамилия сотрудника, должность
department_name Название подразделения
salary Зарплата сотрудника
department_avg_salary Средняя зарплата в подразделении
department_total_salary Фонд оплаты труда подразделения
salary_difference Разница между зарплатой и средней по подразделению
salary_share Доля зарплаты в фонде подразделения, %
salary_status Положение зарплаты относительно средней
Статусы: Below average — ниже средней; Average — равна средней; Above average — выше
средней.
	
SELECT * FROM education.students;
SELECT * FROM education.payments;
SELECT * FROM education.courses;
SELECT * FROM education.enrollments;
SELECT * FROM education.teachers;
SELECT * FROM education.discounts;
SELECT * FROM education.departments;
	
	

SELECT
	t.first_name,
	t.last_name,
	t.job_title,
	d.department_name,
	t.salary,
	round (
		avg(t.salary) OVER (
			PARTITION BY d.department_id
		), 
		2
	) AS department_avg_salary,
	sum(t.salary) OVER (
		PARTITION BY d.department_id
		) 
		AS department_total_salary,
	round(
		t.salary - avg(t.salary) OVER (
			PARTITION BY d.department_id
		), 
		2
	) AS salary_difference,
	
	round(
		t.salary::NUMERIC / NULLIF(sum(t.salary) OVER (
			PARTITION BY d.department_id
		), 
		0
	) * 100,
	2
	) AS salary_share,
	
	CASE 
		WHEN t.salary < round (avg(t.salary) OVER (PARTITION BY d.department_id), 2) THEN 'Below average'
		WHEN t.salary > round (avg(t.salary) OVER (PARTITION BY d.department_id), 2) THEN 'Above average' 
		ELSE 'Average'
	END
	
	AS salary_status
		
FROM education.teachers t

LEFT JOIN education.departments d
ON t.department_id = d.department_id



05 Анализ способов оплаты
Для каждого способа оплаты сформируйте отчёт.
payment_method Способ оплаты
payments_count Количество платежей
total_amount Общая сумма платежей
average_amount Средняя сумма платежа
payments_share Доля от количества всех платежей, %
revenue_share Доля от общей суммы всех платежей, %
Отсортируйте по убыванию доли выручки. Сумма долей выручки должна составлять

SELECT * FROM education.students;
SELECT * FROM education.payments;
SELECT * FROM education.courses;
SELECT * FROM education.enrollments;
SELECT * FROM education.teachers;
SELECT * FROM education.discounts;
SELECT * FROM education.departments;

SELECT 
	p.payment_method,
	count(payment_id) AS payments_count,
	sum(p.amount) AS total_amount,
	round(avg(p.amount), 2) AS average_amount,
	round(count(payment_id)::numeric/ NULLIF(sum(count(payment_id)) OVER (), 0) * 100, 2) AS payments_share,
	round(sum(p.amount)::NUMERIC / NULLIF(sum(sum(p.amount)) OVER (), 0) * 100, 2) AS revenue_share
	
FROM education.payments p
GROUP BY p.payment_method

ORDER BY revenue_share DESC;



06 Платёжное поведение студентов
Для каждого платежа студента определите следующие показатели.
student_name / payment_id Имя и фамилия студента, ID платежа
payment_date / amount Дата и сумма текущего платежа
previous_amount Сумма предыдущего платежа студента
previous_payment_date Дата предыдущего платежа студента
days_between_payments Количество дней между платежами
amount_difference Разница между текущей и предыдущей суммами
amount_change_percent Изменение суммы платежа, %
payment_trend Характер изменения суммы
Статусы: First payment, Increased, Decreased, Unchanged. Для первого платежа показатели,
связанные с предыдущим, равны NULL. Платежи одного дня упорядочиваются по
идентификатору.

SELECT * FROM education.students;
SELECT * FROM education.payments;
SELECT * FROM education.enrollments;

SELECT
	CONCAT(s.first_name, ' ', s.last_name) AS student_name,
	p.payment_id,
	p.payment_date,
	p.amount,
	LAG (p.amount, 1) OVER (PARTITION BY s.student_id ORDER BY p.payment_date, p.payment_id) AS previous_amount,
	LAG (p.payment_date) OVER (PARTITION BY s.student_id ORDER BY p.payment_date, p.payment_id) AS previous_payment_date,
	p.payment_date - LAG (p.payment_date) OVER (PARTITION BY s.student_id ORDER BY p.payment_date, p.payment_id) AS days_between_payments,
	p.amount - LAG (p.amount, 1) OVER (PARTITION BY s.student_id ORDER BY p.payment_date, p.payment_id) AS amount_difference,
	ROUND (
	(p.amount - LAG (p.amount, 1) OVER (PARTITION BY s.student_id ORDER BY p.payment_date, p.payment_id))::numeric
	/ NULLIF (LAG (p.amount, 1) OVER (PARTITION BY s.student_id ORDER BY p.payment_date, p.payment_id), 0) 
	* 100, 2) AS amount_change_percent,
	CASE 
		WHEN p.payment_id IS NULL THEN NULL
		WHEN LAG (p.amount, 1) OVER (PARTITION BY s.student_id ORDER BY p.payment_date, p.payment_id) IS NULL THEN 'First payment'
		WHEN p.amount - LAG (p.amount, 1) OVER (PARTITION BY s.student_id ORDER BY p.payment_date, p.payment_id) > 0 THEN 'Increased'
		WHEN p.amount - LAG (p.amount, 1) OVER (PARTITION BY s.student_id ORDER BY p.payment_date, p.payment_id) < 0 THEN 'Decreased'
		ELSE 'Unchanged'
	END AS payment_trend	
	
FROM education.students s

LEFT JOIN education.enrollments e
ON s.student_id = e.student_id

LEFT JOIN education.payments p
ON e.enrollment_id = p.enrollment_id




