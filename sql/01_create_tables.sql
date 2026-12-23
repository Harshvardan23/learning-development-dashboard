-- =====================================================================
--  Learning and Development Dashboard · step 1: load the two sheets
--  PostgreSQL (pgAdmin 4). Run this file, then the \copy lines in psql,
--  or use pgAdmin: right-click the table > Import/Export Data > Import.
-- =====================================================================

DROP TABLE IF EXISTS candidate_details;
CREATE TABLE candidate_details (
    youtube_enrolment_id_txt                TEXT,
    mobile_number                           BIGINT,
    candidate_id                            BIGINT PRIMARY KEY,
    learning_id                             TEXT,
    cohort_name                             TEXT,
    class_id                                TEXT,
    candidate_status                        TEXT,      -- Ongoing, Dropout, Returned, Draft, OJT completed ...
    id_proof_type                           TEXT,
    id_proof_number                         TEXT,
    date_of_status                          TEXT,      -- dd-mm-yyyy in the export
    candidate_first_name                    TEXT,
    candidate_last_name                     TEXT,
    email                                   TEXT,
    employee_code                           TEXT,
    date_of_joining                         TEXT,
    date_of_exit                            TEXT,
    date_of_enrollment                      TEXT,
    gender                                  TEXT,
    highest_qualification_name              TEXT,
    date_of_birth                           DATE,
    city                                    TEXT,
    district                                TEXT,
    pincode                                 BIGINT,
    state                                   TEXT,
    country                                 TEXT,
    client_id                               BIGINT,
    client_name                             TEXT,
    batch_commencement_date                 DATE,
    ubn_no                                  TEXT,
    client_contract_upload_date             TEXT,
    insurance_type                          TEXT,
    insurance_update_date                   TEXT,
    is_stipend_billed                       INT,
    mode_of_dealing                         TEXT,      -- Inbound, Vendor Managed, Syndicate
    product                                 TEXT,      -- Degree, Core, Apprentice, Technical, Boost ...
    trainer_name                            TEXT,
    regional_head                           TEXT,
    net_pay                                 NUMERIC,
    gross_pay                               NUMERIC,
    source_type                             TEXT,
    medium_name                             TEXT,
    offer_letter_generated                  TEXT,
    id_card_generated                       TEXT,
    admission_letter_generated              TEXT,
    ojt_certificate_generated               TEXT,
    ojt_completion_certificate_generated    TEXT,
    course_completion_certificate_generated TEXT,
    exit_letter_generated                   TEXT,
    modules_assigned                        INT,
    competency_assigned                     INT,
    modules_completed                       INT,
    competencies_completed                  INT,
    youtube_course_name                     TEXT
);

-- One row per candidate x module x competency mark (the WMS view behind the report)
DROP TABLE IF EXISTS module_competency_assessment;
CREATE TABLE module_competency_assessment (
    youtube_candidate_id                           BIGINT,
    youtube_lernern_enrollment_id                  TEXT,
    candidate_name                                 TEXT,
    youtube_candidate_mobile_number                BIGINT,
    source                                         TEXT,   -- batch | offline_assessment
    youtube_client_id                              BIGINT,
    youtube_client_name                            TEXT,
    youtube_mode_of_dealing                        TEXT,
    youtube_regional_head                          TEXT,
    mis_executive                                  TEXT,
    youtube_trainer_name                           TEXT,
    youtube_product                                TEXT,
    youtube_course_name                            TEXT,
    youtube_module_name                            TEXT,
    competency_marked_date                         TIMESTAMPTZ,
    youtube_week_start_competency                  TIMESTAMPTZ,
    youtube_modular_certificate_issued_date        TIMESTAMPTZ,
    youtube_physical_assessment_attachment         TEXT,   -- Yes | No
    youtube_physical_assessment_upload_date        TIMESTAMPTZ,
    youtube_week_start_physical_assessment         TIMESTAMPTZ,
    youtube_competencies_marked_through_assessment TEXT,   -- Yes | No
    youtube_module_marked_through_assessment       TEXT    -- Yes | No
);

-- Unzip data/LD_Dashboard_data.zip into data/ first, then in psql (run from the repo folder):
-- \copy candidate_details            FROM 'data/candidate_details.csv'            WITH (FORMAT csv, HEADER true);
-- \copy module_competency_assessment FROM 'data/module_competency_assessment.csv' WITH (FORMAT csv, HEADER true);
