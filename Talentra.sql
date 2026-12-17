
-- MAster DATA -- 

CREATE DATABASE IF NOT EXISTS talentra_db;



USE talentra_db;
CREATE TABLE country (
    country_id INT AUTO_INCREMENT PRIMARY KEY,
    country_name VARCHAR(100) NOT NULL,
    country_code VARCHAR(5) NOT NULL UNIQUE,
    phone_code VARCHAR(10),
    status ENUM('Active','Inactive') DEFAULT 'Active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;
CREATE TABLE state (
    state_id INT AUTO_INCREMENT PRIMARY KEY,
    country_id INT NOT NULL,
    state_name VARCHAR(100) NOT NULL,
    state_code VARCHAR(10),
    status ENUM('Active','Inactive') DEFAULT 'Active',

    CONSTRAINT fk_state_country
    FOREIGN KEY (country_id)
    REFERENCES country(country_id),

    UNIQUE(country_id, state_name)
) ENGINE=InnoDB;
CREATE TABLE city (
    city_id INT AUTO_INCREMENT PRIMARY KEY,
    state_id INT NOT NULL,
    city_name VARCHAR(100) NOT NULL,
    postal_code VARCHAR(15),
    status ENUM('Active','Inactive') DEFAULT 'Active',

    CONSTRAINT fk_city_state
    FOREIGN KEY (state_id)
    REFERENCES state(state_id),

    UNIQUE(state_id, city_name)
) ENGINE=InnoDB;
CREATE TABLE skill_category (
    category_id INT AUTO_INCREMENT PRIMARY KEY,
    category_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    status ENUM('Active','Inactive') DEFAULT 'Active'
) ENGINE=InnoDB;
CREATE TABLE skill (
    skill_id INT AUTO_INCREMENT PRIMARY KEY,
    category_id INT,
    skill_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    status ENUM('Active','Inactive') DEFAULT 'Active',

    CONSTRAINT fk_skill_category
    FOREIGN KEY (category_id)
    REFERENCES skill_category(category_id)
) ENGINE=InnoDB;
CREATE TABLE qualification (
    qualification_id INT AUTO_INCREMENT PRIMARY KEY,
    qualification_name VARCHAR(150) NOT NULL UNIQUE,
    qualification_level VARCHAR(50),
    description TEXT,
    status ENUM('Active','Inactive') DEFAULT 'Active'
) ENGINE=InnoDB;
CREATE TABLE industry (
    industry_id INT AUTO_INCREMENT PRIMARY KEY,
    industry_name VARCHAR(150) NOT NULL UNIQUE,
    description TEXT,
    status ENUM('Active','Inactive') DEFAULT 'Active'
) ENGINE=InnoDB;
CREATE TABLE job_role (
    job_role_id INT AUTO_INCREMENT PRIMARY KEY,
    industry_id INT,
    role_name VARCHAR(150) NOT NULL,
    description TEXT,
    status ENUM('Active','Inactive') DEFAULT 'Active',

    CONSTRAINT fk_job_role_industry
    FOREIGN KEY (industry_id)
    REFERENCES industry(industry_id),

    UNIQUE(industry_id, role_name)
) ENGINE=InnoDB;
CREATE TABLE employment_type (
    employment_type_id INT AUTO_INCREMENT PRIMARY KEY,
    employment_type_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    status ENUM('Active','Inactive') DEFAULT 'Active'
) ENGINE=InnoDB;
CREATE TABLE work_type (
    work_type_id INT AUTO_INCREMENT PRIMARY KEY,
    work_type_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    status ENUM('Active','Inactive') DEFAULT 'Active'
) ENGINE=InnoDB;
CREATE TABLE language (
    language_id INT AUTO_INCREMENT PRIMARY KEY,
    language_name VARCHAR(100) NOT NULL UNIQUE,
    language_code VARCHAR(10) UNIQUE,
    status ENUM('Active','Inactive') DEFAULT 'Active'
) ENGINE=InnoDB;
CREATE TABLE ui_translation_key (
    translation_key_id INT AUTO_INCREMENT PRIMARY KEY,
    translation_key VARCHAR(150) NOT NULL UNIQUE,
    description TEXT
) ENGINE=InnoDB;
CREATE TABLE ui_translation (
    translation_id INT AUTO_INCREMENT PRIMARY KEY,
    translation_key_id INT NOT NULL,
    language_id INT NOT NULL,
    translated_text TEXT NOT NULL,

    CONSTRAINT fk_translation_key
    FOREIGN KEY (translation_key_id)
    REFERENCES ui_translation_key(translation_key_id),

    CONSTRAINT fk_translation_language
    FOREIGN KEY (language_id)
    REFERENCES language(language_id),

    UNIQUE(translation_key_id, language_id)
) ENGINE=InnoDB;
CREATE TABLE reference_code (
    reference_code_id INT AUTO_INCREMENT PRIMARY KEY,
    translation_key_id INT,
    code_type VARCHAR(100) NOT NULL,
    code_value VARCHAR(100) NOT NULL,
    description TEXT,
    status ENUM('Active','Inactive') DEFAULT 'Active',

    CONSTRAINT fk_reference_translation
    FOREIGN KEY (translation_key_id)
    REFERENCES ui_translation_key(translation_key_id),

    UNIQUE(code_type, code_value)
) ENGINE=InnoDB;

USE talentra_db;

-- ==========================================
-- MODULE 2: CANDIDATE PROFILE
-- ==========================================

-- 1. USER ACCOUNT
CREATE TABLE IF NOT EXISTS user_account (
    user_id INT AUTO_INCREMENT PRIMARY KEY,
    email VARCHAR(150) NOT NULL UNIQUE,
    phone VARCHAR(20) UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    account_status ENUM('Active','Inactive','Blocked')
        DEFAULT 'Active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;


-- 2. CANDIDATE PROFILE
CREATE TABLE IF NOT EXISTS candidate_profile (
    candidate_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL UNIQUE,
    first_name VARCHAR(100) NOT NULL,
    last_name VARCHAR(100),
    date_of_birth DATE,
    gender VARCHAR(30),
    headline VARCHAR(255),
    summary TEXT,
    current_location VARCHAR(150),
    total_experience DECIMAL(4,1) DEFAULT 0,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (user_id)
        REFERENCES user_account(user_id)
) ENGINE=InnoDB;


-- 3. CANDIDATE CONTACT
CREATE TABLE IF NOT EXISTS candidate_contact (
    contact_id INT AUTO_INCREMENT PRIMARY KEY,
    candidate_id INT NOT NULL,
    contact_type ENUM('Email','Phone','Address'),
    contact_value VARCHAR(255) NOT NULL,
    is_primary BOOLEAN DEFAULT FALSE,

    FOREIGN KEY (candidate_id)
        REFERENCES candidate_profile(candidate_id)
) ENGINE=InnoDB;


-- 4. CANDIDATE EDUCATION
CREATE TABLE IF NOT EXISTS candidate_education (
    education_id INT AUTO_INCREMENT PRIMARY KEY,
    candidate_id INT NOT NULL,
    qualification_id INT,
    institution_name VARCHAR(200),
    field_of_study VARCHAR(150),
    start_date DATE,
    end_date DATE,
    grade VARCHAR(50),

    FOREIGN KEY (candidate_id)
        REFERENCES candidate_profile(candidate_id),

    FOREIGN KEY (qualification_id)
        REFERENCES qualification(qualification_id)
) ENGINE=InnoDB;


-- 5. CANDIDATE EXPERIENCE
CREATE TABLE IF NOT EXISTS candidate_experience (
    experience_id INT AUTO_INCREMENT PRIMARY KEY,
    candidate_id INT NOT NULL,
    company_name VARCHAR(200) NOT NULL,
    job_title VARCHAR(150),
    employment_type_id INT,
    start_date DATE,
    end_date DATE,
    is_current BOOLEAN DEFAULT FALSE,
    description TEXT,

    FOREIGN KEY (candidate_id)
        REFERENCES candidate_profile(candidate_id),

    FOREIGN KEY (employment_type_id)
        REFERENCES employment_type(employment_type_id)
) ENGINE=InnoDB;


-- 6. CANDIDATE SKILL
CREATE TABLE IF NOT EXISTS candidate_skill (
    candidate_skill_id INT AUTO_INCREMENT PRIMARY KEY,
    candidate_id INT NOT NULL,
    skill_id INT NOT NULL,
    experience_years DECIMAL(4,1) DEFAULT 0,
    proficiency_level ENUM(
        'Beginner','Intermediate','Advanced','Expert'
    ),

    FOREIGN KEY (candidate_id)
        REFERENCES candidate_profile(candidate_id),

    FOREIGN KEY (skill_id)
        REFERENCES skill(skill_id),

    UNIQUE(candidate_id, skill_id)
) ENGINE=InnoDB;


-- 7. CANDIDATE LANGUAGE
CREATE TABLE IF NOT EXISTS candidate_language (
    candidate_language_id INT AUTO_INCREMENT PRIMARY KEY,
    candidate_id INT NOT NULL,
    language_id INT NOT NULL,
    proficiency_level VARCHAR(50),

    FOREIGN KEY (candidate_id)
        REFERENCES candidate_profile(candidate_id),

    FOREIGN KEY (language_id)
        REFERENCES language(language_id),

    UNIQUE(candidate_id, language_id)
) ENGINE=InnoDB;


-- 8. CANDIDATE PROJECT
CREATE TABLE IF NOT EXISTS candidate_project (
    project_id INT AUTO_INCREMENT PRIMARY KEY,
    candidate_id INT NOT NULL,
    project_title VARCHAR(200) NOT NULL,
    description TEXT,
    technologies_used TEXT,
    project_url VARCHAR(500),
    start_date DATE,
    end_date DATE,

    FOREIGN KEY (candidate_id)
        REFERENCES candidate_profile(candidate_id)
) ENGINE=InnoDB;


-- 9. CANDIDATE CERTIFICATION
CREATE TABLE IF NOT EXISTS candidate_certification (
    certification_id INT AUTO_INCREMENT PRIMARY KEY,
    candidate_id INT NOT NULL,
    certification_name VARCHAR(200) NOT NULL,
    issuing_organization VARCHAR(200),
    issue_date DATE,
    expiry_date DATE,
    credential_id VARCHAR(150),
    credential_url VARCHAR(500),

    FOREIGN KEY (candidate_id)
        REFERENCES candidate_profile(candidate_id)
) ENGINE=InnoDB;


-- 10. CANDIDATE ACCOMPLISHMENT
CREATE TABLE IF NOT EXISTS candidate_accomplishment (
    accomplishment_id INT AUTO_INCREMENT PRIMARY KEY,
    candidate_id INT NOT NULL,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    accomplishment_date DATE,

    FOREIGN KEY (candidate_id)
        REFERENCES candidate_profile(candidate_id)
) ENGINE=InnoDB;


-- 11. CANDIDATE RECOMMENDATION
CREATE TABLE IF NOT EXISTS candidate_recommendation (
    recommendation_id INT AUTO_INCREMENT PRIMARY KEY,
    candidate_id INT NOT NULL,
    recommender_name VARCHAR(150),
    recommender_designation VARCHAR(150),
    recommendation_text TEXT NOT NULL,
    recommendation_date DATE,

    FOREIGN KEY (candidate_id)
        REFERENCES candidate_profile(candidate_id)
) ENGINE=InnoDB;


-- 12. CANDIDATE LINK
CREATE TABLE IF NOT EXISTS candidate_link (
    link_id INT AUTO_INCREMENT PRIMARY KEY,
    candidate_id INT NOT NULL,
    link_type VARCHAR(100),
    link_url VARCHAR(500) NOT NULL,

    FOREIGN KEY (candidate_id)
        REFERENCES candidate_profile(candidate_id)
) ENGINE=InnoDB;


-- 13. CANDIDATE PREFERENCE
CREATE TABLE IF NOT EXISTS candidate_preference (
    preference_id INT AUTO_INCREMENT PRIMARY KEY,
    candidate_id INT NOT NULL UNIQUE,
    expected_salary DECIMAL(12,2),
    current_salary DECIMAL(12,2),
    notice_period_days INT,
    preferred_location VARCHAR(200),
    preferred_employment_type INT,
    preferred_work_type INT,

    FOREIGN KEY (candidate_id)
        REFERENCES candidate_profile(candidate_id),

    FOREIGN KEY (preferred_employment_type)
        REFERENCES employment_type(employment_type_id),

    FOREIGN KEY (preferred_work_type)
        REFERENCES work_type(work_type_id)
) ENGINE=InnoDB;


-- 14. CANDIDATE RESUME
CREATE TABLE IF NOT EXISTS candidate_resume (
    resume_id INT AUTO_INCREMENT PRIMARY KEY,
    candidate_id INT NOT NULL,
    resume_name VARCHAR(200),
    file_path VARCHAR(500) NOT NULL,
    uploaded_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    is_default BOOLEAN DEFAULT FALSE,

    FOREIGN KEY (candidate_id)
        REFERENCES candidate_profile(candidate_id)
) ENGINE=InnoDB;


-- 15. RESUME TEMPLATE
CREATE TABLE IF NOT EXISTS resume_template (
    template_id INT AUTO_INCREMENT PRIMARY KEY,
    template_name VARCHAR(150) NOT NULL,
    description TEXT,
    template_file VARCHAR(500),
    status ENUM('Active','Inactive') DEFAULT 'Active'
) ENGINE=InnoDB;


-- 16. RESUME VERSION
CREATE TABLE IF NOT EXISTS resume_version (
    version_id INT AUTO_INCREMENT PRIMARY KEY,
    resume_id INT NOT NULL,
    template_id INT,
    version_number INT NOT NULL,
    file_path VARCHAR(500),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (resume_id)
        REFERENCES candidate_resume(resume_id),

    FOREIGN KEY (template_id)
        REFERENCES resume_template(template_id),

    UNIQUE(resume_id, version_number)
) ENGINE=InnoDB;


-- 17. PROFILE COMPLETION SCORE
CREATE TABLE IF NOT EXISTS profile_completion_score (
    score_id INT AUTO_INCREMENT PRIMARY KEY,
    candidate_id INT NOT NULL,
    completion_percentage DECIMAL(5,2) DEFAULT 0,
    calculated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (candidate_id)
        REFERENCES candidate_profile(candidate_id)
) ENGINE=InnoDB;


-- 18. PROFILE VIEW HISTORY
CREATE TABLE IF NOT EXISTS profile_view_history (
    view_id INT AUTO_INCREMENT PRIMARY KEY,
    candidate_id INT NOT NULL,
    viewed_by INT NOT NULL,
    viewed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (candidate_id)
        REFERENCES candidate_profile(candidate_id),

    FOREIGN KEY (viewed_by)
        REFERENCES user_account(user_id)
) ENGINE=InnoDB;


-- 19. CANDIDATE ACTIVITY LOG
CREATE TABLE IF NOT EXISTS candidate_activity_log (
    activity_id INT AUTO_INCREMENT PRIMARY KEY,
    candidate_id INT NOT NULL,
    activity_type VARCHAR(100),
    activity_description TEXT,
    activity_time TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (candidate_id)
        REFERENCES candidate_profile(candidate_id)
) ENGINE=InnoDB;


-- 20. CANDIDATE SEARCH HISTORY
CREATE TABLE IF NOT EXISTS candidate_search_history (
    search_id INT AUTO_INCREMENT PRIMARY KEY,
    candidate_id INT NOT NULL,
    search_keyword VARCHAR(255),
    searched_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (candidate_id)
        REFERENCES candidate_profile(candidate_id)
) ENGINE=InnoDB;


-- 21. ASSESSMENT
CREATE TABLE IF NOT EXISTS assessment (
    assessment_id INT AUTO_INCREMENT PRIMARY KEY,
    assessment_name VARCHAR(200) NOT NULL,
    description TEXT,
    duration_minutes INT,
    total_marks DECIMAL(8,2),
    status ENUM('Active','Inactive') DEFAULT 'Active'
) ENGINE=InnoDB;


-- 22. ASSESSMENT ATTEMPT
CREATE TABLE IF NOT EXISTS assessment_attempt (
    attempt_id INT AUTO_INCREMENT PRIMARY KEY,
    assessment_id INT NOT NULL,
    candidate_id INT NOT NULL,
    started_at DATETIME,
    completed_at DATETIME,
    attempt_status ENUM(
        'Started','Completed','Abandoned'
    ) DEFAULT 'Started',

    FOREIGN KEY (assessment_id)
        REFERENCES assessment(assessment_id),

    FOREIGN KEY (candidate_id)
        REFERENCES candidate_profile(candidate_id)
) ENGINE=InnoDB;


-- 23. ASSESSMENT SCORE
CREATE TABLE IF NOT EXISTS assessment_score (
    score_id INT AUTO_INCREMENT PRIMARY KEY,
    attempt_id INT NOT NULL UNIQUE,
    obtained_marks DECIMAL(8,2),
    percentage DECIMAL(5,2),
    result_status ENUM('Pass','Fail','Pending'),

    FOREIGN KEY (attempt_id)
        REFERENCES assessment_attempt(attempt_id)
) ENGINE=InnoDB;


-- 24. COURSE
CREATE TABLE IF NOT EXISTS course (
    course_id INT AUTO_INCREMENT PRIMARY KEY,
    course_name VARCHAR(200) NOT NULL,
    description TEXT,
    provider VARCHAR(150),
    course_url VARCHAR(500),
    status ENUM('Active','Inactive') DEFAULT 'Active'
) ENGINE=InnoDB;


-- 25. COURSE ENROLMENT
CREATE TABLE IF NOT EXISTS course_enrolment (
    enrolment_id INT AUTO_INCREMENT PRIMARY KEY,
    candidate_id INT NOT NULL,
    course_id INT NOT NULL,
    enrolment_date DATE,
    completion_date DATE,
    enrolment_status ENUM(
        'Enrolled','In Progress','Completed','Dropped'
    ) DEFAULT 'Enrolled',

    FOREIGN KEY (candidate_id)
        REFERENCES candidate_profile(candidate_id),

    FOREIGN KEY (course_id)
        REFERENCES course(course_id)
) ENGINE=InnoDB;


-- ==========================================
-- MODULE 2 VERIFICATION
-- ==========================================

SHOW TABLES;

SELECT
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'talentra_db'
ORDER BY TABLE_NAME;

-- ==========================================
-- MODULE 3: JOBS & APPLICATIONS
-- ==========================================

-- 1. JOB REQUIREMENT
CREATE TABLE IF NOT EXISTS job_requirement (
    job_requirement_id INT AUTO_INCREMENT PRIMARY KEY,
    organisation_id INT NOT NULL,
    job_title VARCHAR(200) NOT NULL,
    job_description TEXT,
    job_role_id INT,
    employment_type_id INT,
    work_type_id INT,
    experience_min DECIMAL(4,1),
    experience_max DECIMAL(4,1),
    salary_min DECIMAL(12,2),
    salary_max DECIMAL(12,2),
    vacancies INT DEFAULT 1,
    application_deadline DATE,
    posting_status ENUM(
        'Draft','Pending','Published','Paused','Closed','Cancelled'
    ) DEFAULT 'Draft',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (job_role_id)
        REFERENCES job_role(job_role_id),

    FOREIGN KEY (employment_type_id)
        REFERENCES employment_type(employment_type_id),

    FOREIGN KEY (work_type_id)
        REFERENCES work_type(work_type_id)
) ENGINE=InnoDB;


-- 2. JOB REQUIREMENT STATUS HISTORY
CREATE TABLE IF NOT EXISTS job_requirement_status_history (
    history_id INT AUTO_INCREMENT PRIMARY KEY,
    job_requirement_id INT NOT NULL,
    previous_status VARCHAR(50),
    new_status VARCHAR(50) NOT NULL,
    changed_by INT,
    change_reason TEXT,
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (job_requirement_id)
        REFERENCES job_requirement(job_requirement_id),

    FOREIGN KEY (changed_by)
        REFERENCES user_account(user_id)
) ENGINE=InnoDB;


-- 3. JOB POSITION
CREATE TABLE IF NOT EXISTS job_position (
    job_position_id INT AUTO_INCREMENT PRIMARY KEY,
    job_requirement_id INT NOT NULL,
    position_title VARCHAR(200) NOT NULL,
    city_id INT,
    openings INT DEFAULT 1,
    salary_min DECIMAL(12,2),
    salary_max DECIMAL(12,2),
    position_description TEXT,

    FOREIGN KEY (job_requirement_id)
        REFERENCES job_requirement(job_requirement_id),

    FOREIGN KEY (city_id)
        REFERENCES city(city_id)
) ENGINE=InnoDB;


-- 4. JOB REQUIREMENT SKILL
CREATE TABLE IF NOT EXISTS job_requirement_skill (
    requirement_skill_id INT AUTO_INCREMENT PRIMARY KEY,
    job_requirement_id INT NOT NULL,
    skill_id INT NOT NULL,
    minimum_experience DECIMAL(4,1) DEFAULT 0,
    is_mandatory BOOLEAN DEFAULT TRUE,

    FOREIGN KEY (job_requirement_id)
        REFERENCES job_requirement(job_requirement_id),

    FOREIGN KEY (skill_id)
        REFERENCES skill(skill_id),

    UNIQUE(job_requirement_id, skill_id)
) ENGINE=InnoDB;


-- 5. JOB QUESTIONNAIRE
CREATE TABLE IF NOT EXISTS job_questionnaire (
    questionnaire_id INT AUTO_INCREMENT PRIMARY KEY,
    job_requirement_id INT NOT NULL UNIQUE,
    questionnaire_title VARCHAR(200),
    description TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (job_requirement_id)
        REFERENCES job_requirement(job_requirement_id)
) ENGINE=InnoDB;


-- 6. QUESTIONNAIRE QUESTION
CREATE TABLE IF NOT EXISTS questionnaire_question (
    question_id INT AUTO_INCREMENT PRIMARY KEY,
    questionnaire_id INT NOT NULL,
    question_text TEXT NOT NULL,
    question_type ENUM(
        'Text','Multiple Choice','Yes/No','Number'
    ) DEFAULT 'Text',
    is_mandatory BOOLEAN DEFAULT TRUE,

    FOREIGN KEY (questionnaire_id)
        REFERENCES job_questionnaire(questionnaire_id)
) ENGINE=InnoDB;


-- 7. JOB APPLICATION
CREATE TABLE IF NOT EXISTS job_application (
    application_id INT AUTO_INCREMENT PRIMARY KEY,
    job_position_id INT NOT NULL,
    candidate_id INT NOT NULL,
    application_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    application_status ENUM(
        'Applied','Under Review','Shortlisted',
        'Interview','Selected','Rejected','Withdrawn'
    ) DEFAULT 'Applied',

    FOREIGN KEY (job_position_id)
        REFERENCES job_position(job_position_id),

    FOREIGN KEY (candidate_id)
        REFERENCES candidate_profile(candidate_id),

    UNIQUE(job_position_id, candidate_id)
) ENGINE=InnoDB;


-- 8. APPLICATION STATUS HISTORY
CREATE TABLE IF NOT EXISTS application_status_history (
    history_id INT AUTO_INCREMENT PRIMARY KEY,
    application_id INT NOT NULL,
    previous_status VARCHAR(50),
    new_status VARCHAR(50) NOT NULL,
    changed_by INT,
    remarks TEXT,
    changed_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (application_id)
        REFERENCES job_application(application_id),

    FOREIGN KEY (changed_by)
        REFERENCES user_account(user_id)
) ENGINE=InnoDB;


-- 9. APPLICATION ANSWER
CREATE TABLE IF NOT EXISTS application_answer (
    answer_id INT AUTO_INCREMENT PRIMARY KEY,
    application_id INT NOT NULL,
    question_id INT NOT NULL,
    answer_text TEXT,
    submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (application_id)
        REFERENCES job_application(application_id),

    FOREIGN KEY (question_id)
        REFERENCES questionnaire_question(question_id),

    UNIQUE(application_id, question_id)
) ENGINE=InnoDB;


-- 10. JOB INTERVIEW
CREATE TABLE IF NOT EXISTS job_interview (
    interview_id INT AUTO_INCREMENT PRIMARY KEY,
    application_id INT NOT NULL,
    interviewer_id INT,
    interview_round INT DEFAULT 1,
    interview_type ENUM(
        'Online','Offline','Phone'
    ) DEFAULT 'Online',
    interview_date DATETIME,
    interview_location VARCHAR(255),
    interview_status ENUM(
        'Scheduled','Completed','Cancelled','Rescheduled'
    ) DEFAULT 'Scheduled',
    interview_feedback TEXT,
    rating DECIMAL(3,1),

    FOREIGN KEY (application_id)
        REFERENCES job_application(application_id),

    FOREIGN KEY (interviewer_id)
        REFERENCES user_account(user_id)
) ENGINE=InnoDB;


-- 11. JOB OFFER
CREATE TABLE IF NOT EXISTS job_offer (
    offer_id INT AUTO_INCREMENT PRIMARY KEY,
    application_id INT NOT NULL,
    offered_salary DECIMAL(12,2),
    offer_date DATE,
    expiry_date DATE,
    offer_status ENUM(
        'Pending','Accepted','Rejected','Expired','Withdrawn'
    ) DEFAULT 'Pending',
    offer_document VARCHAR(500),

    FOREIGN KEY (application_id)
        REFERENCES job_application(application_id)
) ENGINE=InnoDB;


-- 12. JOB JOINING
CREATE TABLE IF NOT EXISTS job_joining (
    joining_id INT AUTO_INCREMENT PRIMARY KEY,
    offer_id INT NOT NULL UNIQUE,
    joining_date DATE,
    joining_status ENUM(
        'Pending','Joined','Not Joined','Cancelled'
    ) DEFAULT 'Pending',
    remarks TEXT,

    FOREIGN KEY (offer_id)
        REFERENCES job_offer(offer_id)
) ENGINE=InnoDB;


-- 13. JOB SHORTLIST
CREATE TABLE IF NOT EXISTS job_shortlist (
    shortlist_id INT AUTO_INCREMENT PRIMARY KEY,
    job_requirement_id INT NOT NULL,
    shortlist_name VARCHAR(200),
    description TEXT,
    created_by INT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (job_requirement_id)
        REFERENCES job_requirement(job_requirement_id),

    FOREIGN KEY (created_by)
        REFERENCES user_account(user_id)
) ENGINE=InnoDB;


-- 14. SHORTLIST CANDIDATE
CREATE TABLE IF NOT EXISTS shortlist_candidate (
    shortlist_candidate_id INT AUTO_INCREMENT PRIMARY KEY,
    shortlist_id INT NOT NULL,
    candidate_id INT NOT NULL,
    added_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (shortlist_id)
        REFERENCES job_shortlist(shortlist_id),

    FOREIGN KEY (candidate_id)
        REFERENCES candidate_profile(candidate_id),

    UNIQUE(shortlist_id, candidate_id)
) ENGINE=InnoDB;


-- 15. CANDIDATE BOOKMARK HISTORY
CREATE TABLE IF NOT EXISTS candidate_bookmark_history (
    bookmark_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    candidate_id INT NOT NULL,
    bookmarked_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (user_id)
        REFERENCES user_account(user_id),

    FOREIGN KEY (candidate_id)
        REFERENCES candidate_profile(candidate_id),

    UNIQUE(user_id, candidate_id)
) ENGINE=InnoDB;


-- ==========================================
-- MODULE 3 VERIFICATION
-- ==========================================

SELECT
    TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'talentra_db'
ORDER BY TABLE_NAME;

-- ==========================================
-- MODULE 3 COMPLETED
-- ==========================================

USE talentra_db;

-- ==========================================
-- MODULE 4: ADMINISTRATION
-- ==========================================

-- 1. USER CREDENTIAL
CREATE TABLE IF NOT EXISTS user_credential (
    credential_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    password_updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    last_password_reset DATETIME,
    failed_login_attempts INT DEFAULT 0,
    account_locked BOOLEAN DEFAULT FALSE,

    FOREIGN KEY (user_id)
        REFERENCES user_account(user_id)
) ENGINE=InnoDB;


-- 2. ROLE
CREATE TABLE IF NOT EXISTS role (
    role_id INT AUTO_INCREMENT PRIMARY KEY,
    role_name VARCHAR(100) NOT NULL UNIQUE,
    description TEXT,
    status ENUM('Active','Inactive') DEFAULT 'Active'
) ENGINE=InnoDB;


-- 3. PERMISSION
CREATE TABLE IF NOT EXISTS permission (
    permission_id INT AUTO_INCREMENT PRIMARY KEY,
    permission_name VARCHAR(150) NOT NULL UNIQUE,
    description TEXT,
    module_name VARCHAR(100),
    status ENUM('Active','Inactive') DEFAULT 'Active'
) ENGINE=InnoDB;


-- 4. USER ROLE
CREATE TABLE IF NOT EXISTS user_role (
    user_role_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    role_id INT NOT NULL,
    assigned_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (user_id)
        REFERENCES user_account(user_id),

    FOREIGN KEY (role_id)
        REFERENCES role(role_id),

    UNIQUE(user_id, role_id)
) ENGINE=InnoDB;


-- 5. ROLE PERMISSION
CREATE TABLE IF NOT EXISTS role_permission (
    role_permission_id INT AUTO_INCREMENT PRIMARY KEY,
    role_id INT NOT NULL,
    permission_id INT NOT NULL,

    FOREIGN KEY (role_id)
        REFERENCES role(role_id),

    FOREIGN KEY (permission_id)
        REFERENCES permission(permission_id),

    UNIQUE(role_id, permission_id)
) ENGINE=InnoDB;


-- 6. AUDIT EVENT
CREATE TABLE IF NOT EXISTS audit_event (
    audit_event_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    event_type VARCHAR(100) NOT NULL,
    module_name VARCHAR(100),
    event_description TEXT,
    ip_address VARCHAR(45),
    event_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    FOREIGN KEY (user_id)
        REFERENCES user_account(user_id)
) ENGINE=InnoDB;


-- 7. SYSTEM ERROR
CREATE TABLE IF NOT EXISTS system_error (
    error_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT,
    error_code VARCHAR(100),
    error_message TEXT NOT NULL,
    module_name VARCHAR(100),
    error_timestamp TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    error_status ENUM(
        'Open','Investigating','Resolved'
    ) DEFAULT 'Open',

    FOREIGN KEY (user_id)
        REFERENCES user_account(user_id)
) ENGINE=InnoDB;


-- 8. CONSENT RECORD
CREATE TABLE IF NOT EXISTS consent_record (
    consent_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    consent_type VARCHAR(150) NOT NULL,
    consent_status ENUM('Accepted','Rejected','Withdrawn')
        NOT NULL,
    consent_date TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    consent_version VARCHAR(50),

    FOREIGN KEY (user_id)
        REFERENCES user_account(user_id)
) ENGINE=InnoDB;


-- 9. USER BLOCK
CREATE TABLE IF NOT EXISTS user_block (
    block_id INT AUTO_INCREMENT PRIMARY KEY,
    blocker_user_id INT NOT NULL,
    blocked_user_id INT,
    blocked_organisation_id INT,
    block_reason TEXT,
    blocked_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    block_status ENUM('Active','Removed') DEFAULT 'Active',

    FOREIGN KEY (blocker_user_id)
        REFERENCES user_account(user_id),

    FOREIGN KEY (blocked_user_id)
        REFERENCES user_account(user_id),

    CHECK (
        (blocked_user_id IS NOT NULL
         AND blocked_organisation_id IS NULL)
        OR
        (blocked_user_id IS NULL
         AND blocked_organisation_id IS NOT NULL)
    )
) ENGINE=InnoDB;


-- 10. IDENTITY SESSION
CREATE TABLE IF NOT EXISTS identity_session (
    session_id INT AUTO_INCREMENT PRIMARY KEY,
    user_id INT NOT NULL,
    session_token_hash VARCHAR(255) NOT NULL UNIQUE,
    device_id INT,
    ip_address VARCHAR(45),
    login_time DATETIME DEFAULT CURRENT_TIMESTAMP,
    last_activity DATETIME,
    expiry_time DATETIME,
    session_status ENUM(
        'Active','Expired','Revoked'
    ) DEFAULT 'Active',

    FOREIGN KEY (user_id)
        REFERENCES user_account(user_id)
) ENGINE=InnoDB;


-- ==========================================
-- MODULE 4 VERIFICATION
-- ==========================================

SELECT TABLE_NAME
FROM INFORMATION_SCHEMA.TABLES
WHERE TABLE_SCHEMA = 'talentra_db'
ORDER BY TABLE_NAME;

-- ==========================================
-- MODULE 4 COMPLETED
-- ==========================================

USE talentra_db;

-- 1. ACCOUNT
CREATE TABLE IF NOT EXISTS account (
    account_id INT AUTO_INCREMENT PRIMARY KEY,
    account_name VARCHAR(150) NOT NULL,
    account_type VARCHAR(50) NOT NULL,
    account_status VARCHAR(30) DEFAULT 'Active',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
) ENGINE=InnoDB;


-- 2. ORGANISATION
CREATE TABLE IF NOT EXISTS organisation (
    organisation_id INT AUTO_INCREMENT PRIMARY KEY,
    account_id INT NOT NULL,
    parent_organisation_id INT NULL,
    industry_id INT NULL,
    organisation_name VARCHAR(200) NOT NULL,
    organisation_type VARCHAR(50),
    company_size VARCHAR(50),
    founded_year YEAR,
    website VARCHAR(255),
    logo_url VARCHAR(500),
    description TEXT,
    organisation_status VARCHAR(30) DEFAULT 'Pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_org_account
        FOREIGN KEY (account_id)
        REFERENCES account(account_id),

    CONSTRAINT fk_org_parent
        FOREIGN KEY (parent_organisation_id)
        REFERENCES organisation(organisation_id),

    CONSTRAINT fk_org_industry
        FOREIGN KEY (industry_id)
        REFERENCES industry(industry_id)
) ENGINE=InnoDB;


-- 3. ORGANISATION LOCATION
CREATE TABLE IF NOT EXISTS organisation_location (
    location_id INT AUTO_INCREMENT PRIMARY KEY,
    organisation_id INT NOT NULL,
    city_id INT NOT NULL,
    address TEXT,
    postal_code VARCHAR(20),
    location_type VARCHAR(50),
    is_headquarters BOOLEAN DEFAULT FALSE,

    CONSTRAINT fk_location_org
        FOREIGN KEY (organisation_id)
        REFERENCES organisation(organisation_id),

    CONSTRAINT fk_location_city
        FOREIGN KEY (city_id)
        REFERENCES city(city_id)
) ENGINE=InnoDB;


-- 4. ORGANISATION IDENTIFIER
CREATE TABLE IF NOT EXISTS organisation_identifier (
    identifier_id INT AUTO_INCREMENT PRIMARY KEY,
    organisation_id INT NOT NULL,
    identifier_type VARCHAR(50) NOT NULL,
    identifier_value VARCHAR(150) NOT NULL,
    verification_status VARCHAR(30) DEFAULT 'Pending',
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_identifier_org
        FOREIGN KEY (organisation_id)
        REFERENCES organisation(organisation_id),

    UNIQUE (identifier_type, identifier_value)
) ENGINE=InnoDB;


-- 5. ORGANISATION VERIFICATION
CREATE TABLE IF NOT EXISTS organisation_verification (
    verification_id INT AUTO_INCREMENT PRIMARY KEY,
    organisation_id INT NOT NULL,
    verification_type VARCHAR(50) NOT NULL,
    verification_status VARCHAR(30) DEFAULT 'Pending',
    document_url VARCHAR(500),
    submitted_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    verified_by INT NULL,
    verified_at DATETIME NULL,
    remarks TEXT,

    CONSTRAINT fk_verification_org
        FOREIGN KEY (organisation_id)
        REFERENCES organisation(organisation_id),

    CONSTRAINT fk_verification_user
        FOREIGN KEY (verified_by)
        REFERENCES user_account(user_id)
) ENGINE=InnoDB;


-- 6. ACCOUNT ADMIN
CREATE TABLE IF NOT EXISTS account_admin (
    account_admin_id INT AUTO_INCREMENT PRIMARY KEY,
    account_id INT NOT NULL,
    user_id INT NOT NULL,
    is_primary BOOLEAN DEFAULT FALSE,
    assigned_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_admin_account
        FOREIGN KEY (account_id)
        REFERENCES account(account_id),

    CONSTRAINT fk_admin_user
        FOREIGN KEY (user_id)
        REFERENCES user_account(user_id),

    UNIQUE (account_id, user_id)
) ENGINE=InnoDB;


-- 7. RECRUITER MAPPING
CREATE TABLE IF NOT EXISTS recruiter_mapping (
    recruiter_mapping_id INT AUTO_INCREMENT PRIMARY KEY,
    organisation_id INT NOT NULL,
    user_id INT NOT NULL,
    mapped_from DATETIME NOT NULL DEFAULT CURRENT_TIMESTAMP,
    mapped_until DATETIME NULL,
    mapping_status VARCHAR(30) DEFAULT 'Active',
    assigned_by INT NULL,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT fk_mapping_org
        FOREIGN KEY (organisation_id)
        REFERENCES organisation(organisation_id),

    CONSTRAINT fk_mapping_user
        FOREIGN KEY (user_id)
        REFERENCES user_account(user_id),

    CONSTRAINT fk_mapping_assigner
        FOREIGN KEY (assigned_by)
        REFERENCES user_account(user_id)
) ENGINE=InnoDB;


-- ADD DEFERRED FOREIGN KEYS

ALTER TABLE job_requirement
ADD CONSTRAINT fk_job_requirement_organisation
FOREIGN KEY (organisation_id)
REFERENCES organisation(organisation_id);

ALTER TABLE user_block
ADD CONSTRAINT fk_user_block_organisation
FOREIGN KEY (blocked_organisation_id)
REFERENCES organisation(organisation_id);

