<p align="center">
  <img src="images/banner.png" alt="Learning and Development Dashboard by Harsh Kumar" width="100%">
</p>

<p align="center">
  <img src="https://img.shields.io/badge/Looker%20Studio-002349?style=for-the-badge&logo=looker&logoColor=c29b40" alt="Looker Studio">
  <img src="https://img.shields.io/badge/PostgreSQL-002349?style=for-the-badge&logo=postgresql&logoColor=c29b40" alt="PostgreSQL">
  <img src="https://img.shields.io/badge/Google%20Sheets-002349?style=for-the-badge&logo=googlesheets&logoColor=c29b40" alt="Google Sheets">
  <img src="https://img.shields.io/badge/Data-free%20to%20download-c29b40?style=for-the-badge" alt="Data free to download">
</p>

<p align="center">
  <a href="#-download-the-data"><b>📥 Download the data</b></a> &nbsp;·&nbsp;
  <a href="BUILD_GUIDE.md"><b>🛠️ Build it yourself</b></a> &nbsp;·&nbsp;
  <a href="sql/02_business_questions.sql"><b>🧮 SQL</b></a> &nbsp;·&nbsp;
  <a href="https://harshvardan23.github.io/Harsh_business_analyst_portfolio/"><b>🌐 Portfolio</b></a> &nbsp;·&nbsp;
  <a href="https://www.instagram.com/datadudeharsh/"><b>🎥 Tutorials on Instagram</b></a>
</p>

> **Real work, morphed data.** I built this dashboard at Lernern for the Learning and Development team. Names, phone numbers, clients and figures in this repo are morphed, so you can download everything and rebuild it yourself.

---

## 📚 Table of contents

1. [The problem](#-the-problem)
2. [What I built](#-what-i-built)
3. [The full dashboard](#%EF%B8%8F-the-full-dashboard)
4. [How the data moves](#-how-the-data-moves)
5. [Download the data](#-download-the-data)
6. [Business questions answered](#-business-questions-answered)
7. [Build it yourself](#%EF%B8%8F-build-it-yourself)
8. [What's in this repo](#-whats-in-this-repo)

---

## 🎯 The problem

Lernern places candidates at employer sites for apprenticeships and degree programmes, and trains them module by module. Trainers visit those sites, assess candidates in person and upload proof of each physical assessment.

The L&D team kept asking the same question: **is the training actually landing?** For every client and trainer, they needed to know:

- how many candidates are ongoing right now
- how many modules have been assigned, and how many are completed
- which clients a trainer has physically assessed, and which have **not been visited at all**

The answers sat in two places: the candidate master in the WMS, and a module-by-module competency log. Nobody could see both at once.

## 🧩 What I built

One Looker Studio report, read by the L&D head, trainers and regional heads.

| Section | What it answers |
| --- | --- |
| **Executive summary** | Ongoing candidates, physical assessment attachments (PAA) and modules completed. Pick a trainer to see their own numbers. |
| **Client-trainer summary** | For every client: ongoing candidates, PAA, unique candidates assessed and modules completed. Clients nobody has visited show as *have not assessed*. |
| **Product analysis** | Modules assigned vs modules marked through assessment, by product. |
| **Trainer and industry summary** | Degree and Core side by side for every client. |
| **Trainer workload** | Modules assigned vs completed for each product line, down to the candidate. |

**Filters:** client, client ID, trainer and date range.

| 23,982 | 1,992 | 4,543 | 5 |
| :---: | :---: | :---: | :---: |
| ongoing candidates (Ong Cands) | physical assessment attachments (PAA) | modules completed (Mod Comp) | product lines tracked |

## 🖼️ The full dashboard

<p align="center"><img src="images/full-dashboard.png" alt="The full Learning and Development dashboard" width="100%"></p>

## 🔄 How the data moves

<p align="center"><img src="images/data-flow.png" alt="WMS to PostgreSQL to pgAdmin view to Looker Studio" width="100%"></p>

1. **WMS:** trainers and the operations team log candidates, module competencies and assessment uploads.
2. **PostgreSQL:** the live database behind the WMS.
3. **pgAdmin view:** `view module competency assessment` joins candidates, modules and assessments into one row per candidate per module mark.
4. **Looker Studio:** blends that view with the candidate master on **client ID**, then adds filters and summaries.

## 📥 Download the data

Everything the dashboard uses is in **[`data/LD_Dashboard_data.zip`](data/LD_Dashboard_data.zip)** (3.8 MB). Click it, then **⬇ Download raw file**, and unzip it. You get two CSVs:

| File | Rows | One row is… | Used for |
| --- | ---: | --- | --- |
| `candidate_details.csv` | 49,713 | a candidate | Ongoing candidates, modules assigned and completed, product, trainer |
| `module_competency_assessment.csv` | 34,139 | a module competency marked for a candidate | Physical assessments, modules marked through assessment, weekly trend |

Want a quick look first? The first 200 rows of each are here, and GitHub shows them as a table: [`sample_candidate_details.csv`](data/sample_candidate_details.csv) · [`sample_module_competency_assessment.csv`](data/sample_module_competency_assessment.csv).

<details>
<summary><b>Data dictionary: the columns that matter</b></summary>

**candidate_details**

| Column | Meaning |
| --- | --- |
| `candidate_id` | Unique ID of the candidate |
| `candidate_status` | Ongoing, Dropout, Returned, Draft, OJT completed, Pending for review… |
| `client_id`, `client_name` | The employer where the candidate is placed |
| `product` | Degree, Core, Apprentice, Technical, Boost, Workforce, Initiative, Alliance |
| `trainer_name`, `regional_head` | Who trains and who owns the client |
| `modules_assigned`, `modules_completed` | Modules in the candidate's course, and how many are done |
| `competency_assigned`, `competencies_completed` | The same, one level down |
| `mode_of_dealing` | Inbound, Vendor Managed or Syndicate |

**module_competency_assessment**

| Column | Meaning |
| --- | --- |
| `Youtube_candidate_id` | Joins to `candidate_details.candidate_id` |
| `Youtube_client_id` | Joins to `candidate_details.client_id` (the blend key) |
| `Youtube_product`, `Youtube_course_name`, `youtube_module_name` | What was taught |
| `source` | `batch` (classroom) or `offline_assessment` (physical assessment at the site) |
| `competency_marked_date` | When the competency was marked |
| `Youtube_physical_assessment_attachment` | Yes if a trainer uploaded a physical assessment |
| `Youtube_week_start_physical_assessment` | Monday of the week the assessment was uploaded |
| `Youtube_module_marked_through_assessment` | Yes if the module was passed through that assessment |

</details>

## ❓ Business questions answered

Every query is in [`sql/02_business_questions.sql`](sql/02_business_questions.sql). Load the tables with [`sql/01_create_tables.sql`](sql/01_create_tables.sql), run the queries in PostgreSQL, and check your output against the answers below.

### 1. How many candidates are ongoing, and in which product?

<img src="images/executive-summary.png" alt="Executive summary" width="100%">

```sql
SELECT product, COUNT(*) AS ongoing_candidates
FROM candidate_details
WHERE candidate_status = 'Ongoing'
GROUP BY product
ORDER BY ongoing_candidates DESC;
```

<details><summary><b>Answer</b></summary>

| product    |   ongoing_candidates |
|:-----------|---------------------:|
| Degree     |                8,203 |
| Core       |                4,749 |
| Apprentice |                1,351 |
| Technical  |                  557 |
| Workforce  |                  550 |
| Initiative |                  161 |
| Alliance   |                   68 |
| Boost      |                   56 |
| (blank)    |                   29 |

</details>

Degree (8,203) and Core (4,749) are the same numbers the Trainer and Industry Summary shows under *Degree* and *Core*.

<img src="images/degree-and-core-summary.png" alt="Trainer and industry summary, Degree and Core" width="100%">

***

### 2. How much of the assigned training is actually completed?

<img src="images/workload-and-progress.png" alt="Trainer workload and progress" width="70%">

```sql
SELECT product,
       SUM(modules_assigned)  AS modules_assigned,
       SUM(modules_completed) AS modules_completed
FROM candidate_details
WHERE product IS NOT NULL
GROUP BY product
HAVING SUM(modules_assigned) > 0
ORDER BY modules_assigned DESC;
```

<details><summary><b>Answer</b></summary>

| product    |   modules_assigned |   modules_completed |
|:-----------|-------------------:|--------------------:|
| Degree     |            361,158 |                 686 |
| Core       |            177,952 |                 908 |
| Apprentice |              1,356 |                 123 |
| Technical  |                660 |                  20 |
| Boost      |                 57 |                   0 |

</details>

Degree candidates have **361,158** modules assigned but only **686** completed. That gap is the whole reason this dashboard exists.

***

### 3. How many physical assessments have trainers uploaded?

```sql
SELECT COUNT(*)                               AS physical_assessment_attachments,
       COUNT(DISTINCT m.youtube_candidate_id) AS unique_candidates,
       COUNT(DISTINCT m.youtube_client_id)    AS clients_visited
FROM module_competency_assessment m
WHERE m.youtube_physical_assessment_attachment = 'Yes'
  AND m.youtube_client_id IN (SELECT client_id FROM candidate_details
                              WHERE candidate_status = 'Ongoing');
```

<details><summary><b>Answer</b></summary>

|   physical_assessment_attachments |   unique_candidates |   clients_visited |
|----------------------------------:|--------------------:|------------------:|
|                             1,992 |                 250 |                19 |

</details>

**1,992** is the PAA tile on the dashboard. The `IN (…)` filter does what the blend does: it only counts assessments at clients that have ongoing candidates.

***

### 4. Which big clients has nobody assessed yet?

<img src="images/client-headcount-mapping.png" alt="Client and product-wise headcount mapping" width="100%">

```sql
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
```

<details><summary><b>Answer</b></summary>

|   client_id | client_name                                     |   ongoing_candidates |
|------------:|:------------------------------------------------|---------------------:|
|    57625338 | SUMMIT COMPONENTS LTD.                          |                1,763 |
|    50151238 | SUMMIT LOCK ENGINEERING PVT LTD                 |                  557 |
|    58468356 | BREEZE CR PLANT                                 |                  518 |
|    52709181 | Summit Access Systems Pvt Ltd.                  |                  456 |
|    55995919 | SUMMIT COMPONENTS LIMITED (DCD)                 |                  436 |
|    51929038 | Matrix Systems Group, Noida                     |                  407 |
|    54823717 | Frostline Cooling Solutions Pvt. Ltd. (Gujarat) |                  371 |
|    59149907 | POWERCORE INDUSTRIES LIMITED                    |                  340 |
|    53013259 | Summit Components Ltd.(WRD)                     |                  248 |
|    55153239 | SUMMIT CORPORATION LIMITED - Sector 59          |                  247 |

</details>

These are the *have not assessed* rows on the dashboard. Summit Components alone has **1,763** ongoing candidates and no physical assessment, so it goes first on the trainers' visit list.

***

### 5. Are modules being passed through assessment, by product?

<img src="images/assigned-vs-assessed.png" alt="Modules assigned vs modules through assessment" width="100%">

```sql
SELECT youtube_product AS product,
       COUNT(*) AS modules_assigned,
       COUNT(*) FILTER (WHERE youtube_module_marked_through_assessment = 'Yes') AS marked_through_assessment
FROM module_competency_assessment
GROUP BY youtube_product
ORDER BY modules_assigned DESC;
```

<details><summary><b>Answer</b></summary>

| product    |   modules_assigned |   marked_through_assessment |
|:-----------|-------------------:|----------------------------:|
| Core       |             18,989 |                         534 |
| Degree     |             13,020 |                       1,373 |
| Boost      |                859 |                           0 |
| Apprentice |                841 |                           0 |
| Technical  |                430 |                           0 |

</details>

Only Core and Degree modules are being passed through physical assessment. Boost, Apprentice and Technical have none yet.

***

### 6. Which trainers carry the most ongoing candidates?

```sql
SELECT trainer_name,
       COUNT(*)               AS ongoing_candidates,
       SUM(modules_assigned)  AS modules_assigned,
       SUM(modules_completed) AS modules_completed
FROM candidate_details
WHERE candidate_status = 'Ongoing' AND trainer_name IS NOT NULL
GROUP BY trainer_name
ORDER BY ongoing_candidates DESC;
```

<details><summary><b>Answer</b></summary>

| trainer_name   |   ongoing_candidates |   modules_assigned |   modules_completed |
|:---------------|---------------------:|-------------------:|--------------------:|
| Aarav Sharma   |                6,362 |             91,734 |                 102 |
| Suresh Nair    |                3,255 |             51,408 |                 103 |
| Rohan Verma    |                1,658 |             19,820 |                 107 |
| Devendra Singh |                1,027 |             11,868 |                 123 |
| Aditya Joshi   |                  850 |              7,098 |                  19 |
| Varun Kapoor   |                  577 |              4,492 |                  38 |
| Vikram Patel   |                  396 |              1,693 |                 248 |
| Rajesh Gupta   |                  278 |              4,134 |                  62 |
| Karan Malhotra |                  132 |              1,688 |                  17 |
| Amitabh Roy    |                  121 |                630 |                   0 |
| Siddharth Rao  |                   41 |                162 |                   0 |

</details>

***

### 7. Week by week, how many physical assessments come in?

```sql
SELECT youtube_week_start_physical_assessment::date AS week_start,
       COUNT(*)                                     AS attachments,
       COUNT(DISTINCT youtube_candidate_id)         AS candidates
FROM module_competency_assessment
WHERE youtube_physical_assessment_attachment = 'Yes'
GROUP BY 1
ORDER BY 1;
```

<details><summary><b>Answer</b></summary>

| week_start   |   attachments |   candidates |
|:-------------|--------------:|-------------:|
| 2026-05-04   |            40 |            2 |
| 2026-05-11   |           184 |           70 |
| 2026-05-18   |            41 |           17 |
| 2026-05-25   |           115 |           24 |
| 2026-06-01   |           101 |           34 |
| 2026-06-08   |             3 |            3 |
| 2026-06-15   |           534 |           19 |
| 2026-06-22   |            13 |            5 |
| 2026-06-29   |            36 |           35 |
| 2026-07-13   |            31 |            8 |
| 2026-07-20   |           466 |           40 |
| 2026-07-27   |            90 |           15 |
| 2026-08-03   |           322 |           39 |
| 2026-08-10   |            52 |            5 |
| 2026-08-17   |           224 |            9 |
| 2026-11-30   |            39 |            3 |

</details>

Assessments arrive in bursts (534 in the week of 15 June, 466 in the week of 20 July), not as a steady flow. That's why the report has a date-range filter.

## 🛠️ Build it yourself

The full click-by-click guide is in **[BUILD_GUIDE.md](BUILD_GUIDE.md)**. In short:

1. **Get the data in:** unzip `LD_Dashboard_data.zip` and import both CSVs into one Google Sheet, one tab each. (Or load them into PostgreSQL with `sql/01_create_tables.sql`.)
2. **Connect Looker Studio:** add both tabs as data sources.
3. **Create the calculated fields:** *Ongoing candidates*, *PAA*, *Visited industries* and *Modules marked through assessment*. All the formulas are in the guide.
4. **Blend** the two sources on **client ID**.
5. **Build the five sections**, top to bottom, and check your numbers against this README.

> 🎥 I'm teaching this build live on **[Instagram @datadudeharsh](https://www.instagram.com/datadudeharsh/)**. Download the data, follow along, and tag me when yours is done.

## 📁 What's in this repo

```
learning-development-dashboard/
├── README.md                  ← you are here: the case study
├── BUILD_GUIDE.md             ← step-by-step rebuild in Looker Studio
├── data/
│   ├── LD_Dashboard_data.zip  ← both CSVs, full data
│   ├── sample_candidate_details.csv
│   └── sample_module_competency_assessment.csv
├── sql/
│   ├── 01_create_tables.sql   ← PostgreSQL tables + import
│   └── 02_business_questions.sql
└── images/                    ← banner, data flow, dashboard screenshots
```

---

<p align="center">
  Built by <b>Harsh Kumar</b>, Business Analyst ·
  <a href="https://harshvardan23.github.io/Harsh_business_analyst_portfolio/">Portfolio</a> ·
  <a href="https://www.linkedin.com/in/harsh-kumar-99263b283/">LinkedIn</a> ·
  <a href="https://www.instagram.com/datadudeharsh/">Instagram</a> ·
  <a href="https://github.com/Harshvardan23">More projects</a>
  <br><br>
  If this helped you, <b>⭐ star the repo</b> so others can find it.
</p>
