/* NINJA TELECOMMUNICATION CUSTOMER PROFILING */

WITH table_summary AS (
	SELECT
		account_number,
		year_month,
		SUM(data_subscribed) AS subscriptions,
		SUM(bonus_used) AS bonus_used
	FROM
		telecom
	GROUP BY
		account_number,
		year_month
	ORDER BY 
		account_number
),
null_remover AS (
	SELECT
		account_number,
		year_month,
		CASE
			WHEN subscriptions > 0 THEN subscriptions
			ELSE NULL
		END AS subscriptions,
		CASE
			WHEN bonus_used > 0 THEN bonus_used
			ELSE NULL
		END AS bonus_used
	FROM
		table_summary
),
count_table AS (
	SELECT
		account_number,
		COUNT(subscriptions) AS sub_count,
		COUNT(bonus_used) AS bonus_count
	FROM
		null_remover
	GROUP BY
		account_number
),
score_table AS (
	SELECT
		account_number,
		CASE
			WHEN sub_count = 6 THEN 20
			WHEN sub_count = 5 THEN 15
			WHEN sub_count = 4 THEN 10
			WHEN sub_count = 0 THEN 1
			ELSE 5
		END AS sub_score,
		CASE
			WHEN bonus_count = 0 THEN 20
			WHEN bonus_count = 1 THEN 15
			WHEN bonus_count = 2 THEN 10
			WHEN bonus_count = 6 THEN 1
			ELSE 5
		END AS bonus_score
	FROM
		count_table
	GROUP BY
		account_number,
		sub_count,
		bonus_count
),
percentage_table AS (
	SELECT
		account_number,
		sub_score,
		bonus_score,
		(sub_score + bonus_score) AS total_score,
		ROUND((sub_score + bonus_score) / 40.0, 3) AS percentage_score
	FROM
		score_table
	GROUP BY
		account_number,
		sub_score,
		bonus_score
),
classification_table AS (
	SELECT
		account_number,
		percentage_score,
		CASE
			WHEN percentage_score > 0.85 THEN 'Tier 1 Priority Service'
			WHEN percentage_score >= 0.75 AND percentage_score <= 0.85 THEN 'Tier 2 Priority Service'
			WHEN percentage_score > 0.60 AND percentage_score < 0.75 THEN 'Tier 3 Priority Service + Incentives'
			ELSE 'Tier 4 Priority Marketing + Incentives'
		END AS classification
	FROM
		percentage_table
	GROUP BY
		account_number,
		percentage_score
)
	SELECT
		classification,
		COUNT(classification) AS frequency
	FROM
		classification_table
	GROUP BY
		classification