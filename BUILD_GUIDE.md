<p align="center"><img src="images/banner.png" alt="Learning and Development Dashboard" width="100%"></p>

# 🛠️ Build guide: Learning and Development Dashboard

**Time needed:** about 2–3 hours. **Cost:** ₹0. **You need:** a Google account.

Follow these parts in order. At the end of each one there's a ✅ **check** with the numbers you should see. If yours match, move on.

| Part | What you do | Time |
| --- | --- | --- |
| [1](#part-1-get-the-data-into-google-sheets) | Get the data into Google Sheets | 10 min |
| [2](#part-2-connect-looker-studio) | Connect Looker Studio and set the theme | 10 min |
| [3](#part-3-create-the-calculated-fields) | Create the calculated fields | 20 min |
| [4](#part-4-blend-the-two-sources) | Blend the two sources | 15 min |
| [5](#part-5-build-the-report-section-by-section) | Build the report, section by section | 90 min |
| [6](#part-6-optional-do-it-the-real-way-with-postgresql) | Optional: load it into PostgreSQL the way it runs at work | 30 min |

---

## Part 1: Get the data into Google Sheets

1. Download [`data/LD_Dashboard_data.zip`](data/LD_Dashboard_data.zip). Click the file, then the **⬇ Download raw file** button, and unzip it.
2. Open [sheets.new](https://sheets.new) to start a blank Google Sheet, and name it **LD Dashboard**.
3. **File → Import → Upload** → pick `module_competency_assessment.csv` → Import location: **Replace current sheet** → **Import data**. Rename the tab to `view module competency assessme`.
4. **File → Import → Upload** again → pick `candidate_details.csv` → Import location: **Insert new sheet(s)** → **Import data**. Rename the tab to `Youtube Candidate details`.
5. You now have two tabs:
   - `view module competency assessme`: one row per module competency marked for a candidate
   - `Youtube Candidate details`: one row per candidate

✅ **Check:** the first tab has **34,139** data rows and the second has **49,713**.

> 💡 The `Youtube_` prefix on some column names is just how I labelled the export for this tutorial. Keep the names as they are, so the formulas below work when you copy them.

## Part 2: Connect Looker Studio

1. Go to [lookerstudio.google.com](https://lookerstudio.google.com) → **Blank report**.
2. Pick **Google Sheets** → your spreadsheet → the `view module competency assessme` tab → **Add**.
3. **Resource → Manage added data sources → Add a data source** → Google Sheets → same file → the `Youtube Candidate details` tab.
4. In each source, set these field types (**Resource → Manage added data sources → Edit**):
   - `Youtube_client_id`, `client_id`, `Youtube_candidate_id`, `candidate_id`: **Text**. IDs are labels, not numbers to add up.
   - `competency_marked_date`, `Youtube_week_start_physical_assessment`: **Date**.
5. **Theme and layout → Customize**. These are the colours in my report:

| Use | Colour |
| --- | --- |
| Page header bar, table headers | `#0E5E5D` teal |
| Section tabs ("EXECUTIVE SUMMARY") | `#175DCC` blue |
| Headline tile, filter buttons | `#19224D` navy |
| Line 1 (assigned) | `#0E5E5D` teal |
| Line 2 (completed / assessed) | `#EB9E36` orange |
| Table heatmap | `#C5CAE8` lavender and `#D6ECD7` green |

Font: **Roboto** everywhere. Canvas: **1400 × 2050 px** (Page → Current page settings → Canvas size → Custom).

## Part 3: Create the calculated fields

To add each one: **Resource → Manage added data sources → Edit → Add a field**.

**On `view module competency assessme`**

| Field name | Formula | Type |
| --- | --- | --- |
| PAA | `COUNT(CASE WHEN Youtube_physical_assessment_attachment = "Yes" THEN Youtube_candidate_id END)` | Number |
| PAA (unique candidates) | `COUNT_DISTINCT(CASE WHEN Youtube_physical_assessment_attachment = "Yes" THEN Youtube_candidate_id END)` | Number |
| Visited Industries | `CASE WHEN Youtube_physical_assessment_attachment = "Yes" THEN Youtube_client_name ELSE "have not assessed" END` | Text |
| Modules assigned | `COUNT(youtube_module_name)` | Number |
| Modules marked through assessment | `SUM(CASE WHEN Youtube_module_marked_through_assessment = "Yes" THEN 1 ELSE 0 END)` | Number |

**On `Youtube Candidate details`**

| Field name | Formula | Type |
| --- | --- | --- |
| Ong Cands | `COUNT_DISTINCT(CASE WHEN candidate_status = "Ongoing" THEN candidate_id END)` | Number |
| Mod Comp | `SUM(modules_completed)` | Number |
| Modules assigned (candidate) | `SUM(modules_assigned)` | Number |

✅ **Check:** drop a scorecard for each field on a blank page. **Ong Cands** should read **15,724**, **PAA** should read **2,291** and **Modules marked through assessment** should read **1,907**. They change once you blend in Part 4.

## Part 4: Blend the two sources

The executive summary and the client table need fields from both sheets, joined on the client.

1. Select any chart → **Blend data** (under the data source in the Setup panel).
2. **Table 1:** `Youtube Candidate details`
   - Dimensions: `client_id`, `client_name`
   - Metrics: `Ong Cands`, `Mod Comp`
3. **Join another table → Table 2:** `view module competency assessme`
   - Dimensions: `Youtube_client_id`, `Visited Industries`, `Youtube_week_start_physical_assessment`
   - Metrics: `PAA`, `PAA (unique candidates)`
   - Date range dimension: `Youtube_week_start_physical_assessment`
4. **Join configuration:** Left outer, on `client_id` = `Youtube_client_id`.
5. Name the blend **LD blend** and click **Save**.

✅ **Check:** scorecards on the blend show **PAA 1,992** and **Mod Comp 4,543**, the same as the tiles at the top of my dashboard. **Ong Cands** lands within a few of my **23,982** (I get 23,979 with no date filter).

## Part 5: Build the report, section by section

Build top to bottom. Each section matches a screenshot in the [README](README.md).

### 5.1 Header

- **Rectangle** across the top, full width, fill `#0E5E5D`. Text: **MODULE COMPETENCY ASSESSMENT**, white, bold, 28 px, plus a smaller "(till ‹date›)".
- A white rounded box on the right for the company logo.

### 5.2 Executive summary

- A **section tab**: a rounded rectangle in `#175DCC` with the white text **EXECUTIVE SUMMARY**, sitting on the top edge of a light grey bordered box.
- **3 scorecards** on the LD blend:
  - **Ong Cands**: fill `#19224D` (navy), slightly bigger than the others
  - **PAA**: fill `#0E5E5D`
  - **Mod Comp**: fill `#0E5E5D`
- A teal text box: *Please select a specific Trainer from the filters to view their Executive Summary.*

### 5.3 Client-trainer summary

- A section tab, **CLIENT-TRAINER SUMMARY**.
- **4 drop-down controls**, top right, styled navy: `Youtube_client_name`, **Date range**, `Youtube_client_id`, `Youtube_trainer_name`.
- **Table: "Client - Product wise headcount mapping"** on the LD blend:
  - Dimensions: `client_id`, `client_name`, `Visited Industries`
  - Metrics: Ong Cands, PAA, PAA (unique candidates), Mod Comp
  - Style → turn on **Show summary row**, and colour each metric with a light **heatmap**: lavender on Ong Cands, pink on PAA unique, yellow on Mod Comp.

### 5.4 Product analysis

- **Combo or smoothed line chart: "Modules Assigned vs. Modules through Assessment"**
  - Source: `view module competency assessme`
  - Dimension: `Youtube_product`
  - Metrics: Modules assigned (teal line with area fill), Modules marked through assessment (orange line)
  - Style: data labels on, smooth lines on
- **Dimension control** (the navy "Dimension" button). Add a control → **Dimension control**, with options `Youtube_product`, `Youtube_course_name` and `youtube_module_name`, so viewers can switch the chart's x-axis.

### 5.5 Trainer and industry summary

- **Table** (source `view module competency assessme`): `Youtube_client_id`, `Youtube_client_name`, `Youtube_course_name` | Modules assigned, Modules marked through assessment. Use a lavender heatmap on assigned and green on marked.
- **Pivot table** (source `Youtube Candidate details`):
  - Rows: `client_id`, `client_name`
  - Column: `product`, filtered to Degree and Core
  - Metrics: Ong Cands, Modules assigned (candidate), Mod Comp

### 5.6 Trainer workload and progress

- **Smoothed line chart** (source `Youtube Candidate details`): dimension `product`; metrics Modules assigned (candidate) in teal, Mod Comp in orange; data labels on.
- **Candidate table** beside it: `Youtube_client_id`, `Youtube_lernern_enrollment_id`, `candidate_name`, `youtube_regional_head`, `Youtube_candidate_mobile_number`.

✅ **Final check:**

| Where | Number |
| --- | --- |
| Ong Cands tile | 23,982 (within a few) |
| PAA tile | 1,992 |
| Mod Comp tile | 4,543 |
| Product chart, Core | 18,989 assigned · 534 through assessment |
| Product chart, Degree | 13,020 assigned · 1,373 through assessment |
| Workload chart, Degree | 361,158 assigned · 686 completed |
| Workload chart, Core | 177,952 assigned · 908 completed |

## Part 6 (optional): Do it the real way, with PostgreSQL

At work the report doesn't read a spreadsheet. It reads a PostgreSQL view that the WMS writes to. To practise that:

1. Install [PostgreSQL](https://www.postgresql.org/download/), which includes pgAdmin 4.
2. In pgAdmin, create a database `lernern_ld`, open the **Query Tool** and run [`sql/01_create_tables.sql`](sql/01_create_tables.sql).
3. Import each CSV: right-click the table → **Import/Export Data** → Import → choose the file → **Header: on** → OK.
4. Run [`sql/02_business_questions.sql`](sql/02_business_questions.sql) one query at a time (select it and press F5). Compare your output with the answers in the README.
5. To connect Looker Studio, use the **PostgreSQL** connector instead of Google Sheets. Your database has to be reachable from the internet, for example on a free cloud database such as Neon or Supabase.

---

<p align="center">Stuck? Message me on <a href="https://www.instagram.com/datadudeharsh/">Instagram @datadudeharsh</a>. Built by <b>Harsh Kumar</b>.</p>
