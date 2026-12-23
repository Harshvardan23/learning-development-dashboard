-- =====================================================================
--  Learning and Development Dashboard · step 2: answer the questions
--  Every query matches a chart on the dashboard. Expected answers are
--  in the README so you can check your work.
-- =====================================================================

-- Q1. How many candidates are ongoing right now, and in which product?
SELECT product,
       COUNT(*) AS ongoing_candidates
FROM candidate_details
WHERE candidate_status = 'Ongoing'
GROUP BY product
ORDER BY ongoing_candidates DESC;

-- Q2. Trainer workload: modules assigned vs completed, by product
SELECT product,
       SUM(modules_assigned)  AS modules_assigned,
       SUM(modules_completed) AS modules_completed
FROM candidate_details
WHERE product IS NOT NULL
GROUP BY product
HAVING SUM(modules_assigned) > 0
ORDER BY modules_assigned DESC;

-- Q3. How many physical assessments were uploaded at clients with ongoing candidates?
--     (PAA tile and the "Physical Assessment Attachment" columns)
SELECT COUNT(*)                             AS physical_assessment_attachments,
       COUNT(DISTINCT m.youtube_candidate_id) AS unique_candidates,
       COUNT(DISTINCT m.youtube_client_id)    AS clients_visited
FROM module_competency_assessment m
WHERE m.youtube_physical_assessment_attachment = 'Yes'
  AND m.youtube_client_id IN (SELECT client_id FROM candidate_details WHERE candidate_status = 'Ongoing');

-- Q4. Which clients have the most ongoing candidates but no physical assessment yet?
WITH ongoing AS (
    SELECT client_id, client_name, COUNT(*) AS ongoing_candidates
    FROM candidate_details
    WHERE candidate_status = 'Ongoing' AND client_id IS NOT NULL
    GROUP BY client_id, client_name
), assessed AS (
    SELECT DISTINCT youtube_client_id AS client_id
    FROM module_competency_assessment
    WHERE youtube_physical_assessment_attachment = 'Yes'
)
SELECT o.client_id, o.client_name, o.ongoing_candidates
FROM ongoing o
LEFT JOIN assessed a ON a.client_id = o.client_id
WHERE a.client_id IS NULL
ORDER BY o.ongoing_candidates DESC
LIMIT 10;

-- Q5. Modules assigned vs modules marked through assessment, by product
SELECT youtube_product                                                     AS product,
       COUNT(*)                                                            AS modules_assigned,
       COUNT(*) FILTER (WHERE youtube_module_marked_through_assessment = 'Yes') AS marked_through_assessment
FROM module_competency_assessment
GROUP BY youtube_product
ORDER BY modules_assigned DESC;

-- Q6. Which trainers carry the most ongoing candidates?
SELECT trainer_name,
       COUNT(*)               AS ongoing_candidates,
       SUM(modules_assigned)  AS modules_assigned,
       SUM(modules_completed) AS modules_completed
FROM candidate_details
WHERE candidate_status = 'Ongoing' AND trainer_name IS NOT NULL
GROUP BY trainer_name
ORDER BY ongoing_candidates DESC;

-- Q7. Week by week: how many physical assessments were uploaded?
SELECT youtube_week_start_physical_assessment::date AS week_start,
       COUNT(*)                                     AS attachments,
       COUNT(DISTINCT youtube_candidate_id)         AS candidates
FROM module_competency_assessment
WHERE youtube_physical_assessment_attachment = 'Yes'
GROUP BY 1
ORDER BY 1;
