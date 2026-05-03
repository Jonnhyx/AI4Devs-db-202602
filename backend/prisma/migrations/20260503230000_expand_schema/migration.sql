BEGIN;

ALTER TABLE IF EXISTS "Candidate" RENAME TO candidate;
ALTER TABLE IF EXISTS "Education" RENAME TO education;
ALTER TABLE IF EXISTS "WorkExperience" RENAME TO work_experience;
ALTER TABLE IF EXISTS "Resume" RENAME TO resume;

DO $$
BEGIN
    IF EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_schema = 'public' AND table_name = 'candidate' AND column_name = 'firstName'
    ) THEN
        ALTER TABLE candidate RENAME COLUMN "firstName" TO first_name;
    END IF;

    IF EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_schema = 'public' AND table_name = 'candidate' AND column_name = 'lastName'
    ) THEN
        ALTER TABLE candidate RENAME COLUMN "lastName" TO last_name;
    END IF;

    IF EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_schema = 'public' AND table_name = 'education' AND column_name = 'startDate'
    ) THEN
        ALTER TABLE education RENAME COLUMN "startDate" TO start_date;
    END IF;

    IF EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_schema = 'public' AND table_name = 'education' AND column_name = 'endDate'
    ) THEN
        ALTER TABLE education RENAME COLUMN "endDate" TO end_date;
    END IF;

    IF EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_schema = 'public' AND table_name = 'education' AND column_name = 'candidateId'
    ) THEN
        ALTER TABLE education RENAME COLUMN "candidateId" TO candidate_id;
    END IF;

    IF EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_schema = 'public' AND table_name = 'work_experience' AND column_name = 'startDate'
    ) THEN
        ALTER TABLE work_experience RENAME COLUMN "startDate" TO start_date;
    END IF;

    IF EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_schema = 'public' AND table_name = 'work_experience' AND column_name = 'endDate'
    ) THEN
        ALTER TABLE work_experience RENAME COLUMN "endDate" TO end_date;
    END IF;

    IF EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_schema = 'public' AND table_name = 'work_experience' AND column_name = 'candidateId'
    ) THEN
        ALTER TABLE work_experience RENAME COLUMN "candidateId" TO candidate_id;
    END IF;

    IF EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_schema = 'public' AND table_name = 'resume' AND column_name = 'filePath'
    ) THEN
        ALTER TABLE resume RENAME COLUMN "filePath" TO file_path;
    END IF;

    IF EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_schema = 'public' AND table_name = 'resume' AND column_name = 'fileType'
    ) THEN
        ALTER TABLE resume RENAME COLUMN "fileType" TO file_type;
    END IF;

    IF EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_schema = 'public' AND table_name = 'resume' AND column_name = 'uploadDate'
    ) THEN
        ALTER TABLE resume RENAME COLUMN "uploadDate" TO upload_date;
    END IF;

    IF EXISTS (
        SELECT 1
        FROM information_schema.columns
        WHERE table_schema = 'public' AND table_name = 'resume' AND column_name = 'candidateId'
    ) THEN
        ALTER TABLE resume RENAME COLUMN "candidateId" TO candidate_id;
    END IF;
END $$;

CREATE TABLE IF NOT EXISTS company (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    description TEXT,
    CONSTRAINT company_name_key UNIQUE (name)
);

CREATE TABLE IF NOT EXISTS employee_role (
    id SERIAL PRIMARY KEY,
    code VARCHAR(50) NOT NULL,
    description TEXT,
    CONSTRAINT employee_role_code_key UNIQUE (code),
    CONSTRAINT employee_role_code_not_blank_chk CHECK (btrim(code) <> '')
);

CREATE TABLE IF NOT EXISTS position_status (
    id SERIAL PRIMARY KEY,
    code VARCHAR(30) NOT NULL,
    description TEXT,
    CONSTRAINT position_status_code_key UNIQUE (code),
    CONSTRAINT position_status_code_not_blank_chk CHECK (btrim(code) <> '')
);

CREATE TABLE IF NOT EXISTS employment_type (
    id SERIAL PRIMARY KEY,
    code VARCHAR(30) NOT NULL,
    description TEXT,
    CONSTRAINT employment_type_code_key UNIQUE (code),
    CONSTRAINT employment_type_code_not_blank_chk CHECK (btrim(code) <> '')
);

CREATE TABLE IF NOT EXISTS application_status (
    id SERIAL PRIMARY KEY,
    code VARCHAR(30) NOT NULL,
    description TEXT,
    CONSTRAINT application_status_code_key UNIQUE (code),
    CONSTRAINT application_status_code_not_blank_chk CHECK (btrim(code) <> '')
);

CREATE TABLE IF NOT EXISTS interview_result (
    id SERIAL PRIMARY KEY,
    code VARCHAR(30) NOT NULL,
    description TEXT,
    CONSTRAINT interview_result_code_key UNIQUE (code),
    CONSTRAINT interview_result_code_not_blank_chk CHECK (btrim(code) <> '')
);

CREATE TABLE IF NOT EXISTS interview_flow (
    id SERIAL PRIMARY KEY,
    description TEXT NOT NULL,
    CONSTRAINT interview_flow_description_not_blank_chk CHECK (btrim(description) <> '')
);

CREATE TABLE IF NOT EXISTS interview_type (
    id SERIAL PRIMARY KEY,
    name VARCHAR(100) NOT NULL,
    description TEXT,
    CONSTRAINT interview_type_name_key UNIQUE (name),
    CONSTRAINT interview_type_name_not_blank_chk CHECK (btrim(name) <> '')
);

CREATE TABLE IF NOT EXISTS employee (
    id SERIAL PRIMARY KEY,
    company_id INTEGER NOT NULL,
    role_id INTEGER NOT NULL,
    name VARCHAR(150) NOT NULL,
    email VARCHAR(255) NOT NULL,
    is_active BOOLEAN NOT NULL DEFAULT TRUE,
    CONSTRAINT employee_company_id_email_key UNIQUE (company_id, email)
);

CREATE TABLE IF NOT EXISTS position (
    id SERIAL PRIMARY KEY,
    company_id INTEGER NOT NULL,
    interview_flow_id INTEGER NOT NULL,
    status_id INTEGER NOT NULL,
    employment_type_id INTEGER NOT NULL,
    title VARCHAR(200) NOT NULL,
    description TEXT,
    is_visible BOOLEAN NOT NULL DEFAULT TRUE,
    location VARCHAR(150),
    job_description TEXT,
    requirements TEXT,
    responsibilities TEXT,
    salary_min DECIMAL(10,2),
    salary_max DECIMAL(10,2),
    benefits TEXT,
    application_deadline DATE,
    contact_info VARCHAR(255),
    CONSTRAINT position_interview_flow_id_key UNIQUE (interview_flow_id),
    CONSTRAINT position_salary_range_chk CHECK (
        salary_min IS NULL OR salary_max IS NULL OR salary_min <= salary_max
    )
);

CREATE TABLE IF NOT EXISTS interview_step (
    id SERIAL PRIMARY KEY,
    interview_flow_id INTEGER NOT NULL,
    interview_type_id INTEGER NOT NULL,
    name VARCHAR(150) NOT NULL,
    order_index INTEGER NOT NULL,
    CONSTRAINT interview_step_interview_flow_id_order_index_key UNIQUE (interview_flow_id, order_index),
    CONSTRAINT interview_step_order_index_positive_chk CHECK (order_index > 0)
);

CREATE TABLE IF NOT EXISTS application (
    id SERIAL PRIMARY KEY,
    position_id INTEGER NOT NULL,
    candidate_id INTEGER NOT NULL,
    status_id INTEGER NOT NULL,
    application_date DATE NOT NULL DEFAULT CURRENT_DATE,
    notes TEXT,
    CONSTRAINT application_position_id_candidate_id_key UNIQUE (position_id, candidate_id)
);

CREATE TABLE IF NOT EXISTS interview (
    id SERIAL PRIMARY KEY,
    application_id INTEGER NOT NULL,
    interview_step_id INTEGER NOT NULL,
    employee_id INTEGER NOT NULL,
    result_id INTEGER NOT NULL,
    interview_date TIMESTAMPTZ(3) NOT NULL,
    score SMALLINT,
    notes TEXT,
    CONSTRAINT interview_application_id_interview_step_id_key UNIQUE (application_id, interview_step_id),
    CONSTRAINT interview_score_range_chk CHECK (score IS NULL OR score BETWEEN 0 AND 100)
);

DO $$
BEGIN
    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'employee_company_id_fkey') THEN
        ALTER TABLE employee
            ADD CONSTRAINT employee_company_id_fkey
            FOREIGN KEY (company_id) REFERENCES company(id)
            ON DELETE RESTRICT ON UPDATE RESTRICT;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'employee_role_id_fkey') THEN
        ALTER TABLE employee
            ADD CONSTRAINT employee_role_id_fkey
            FOREIGN KEY (role_id) REFERENCES employee_role(id)
            ON DELETE RESTRICT ON UPDATE RESTRICT;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'position_company_id_fkey') THEN
        ALTER TABLE position
            ADD CONSTRAINT position_company_id_fkey
            FOREIGN KEY (company_id) REFERENCES company(id)
            ON DELETE RESTRICT ON UPDATE RESTRICT;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'position_interview_flow_id_fkey') THEN
        ALTER TABLE position
            ADD CONSTRAINT position_interview_flow_id_fkey
            FOREIGN KEY (interview_flow_id) REFERENCES interview_flow(id)
            ON DELETE RESTRICT ON UPDATE RESTRICT;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'position_status_id_fkey') THEN
        ALTER TABLE position
            ADD CONSTRAINT position_status_id_fkey
            FOREIGN KEY (status_id) REFERENCES position_status(id)
            ON DELETE RESTRICT ON UPDATE RESTRICT;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'position_employment_type_id_fkey') THEN
        ALTER TABLE position
            ADD CONSTRAINT position_employment_type_id_fkey
            FOREIGN KEY (employment_type_id) REFERENCES employment_type(id)
            ON DELETE RESTRICT ON UPDATE RESTRICT;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'interview_step_interview_flow_id_fkey') THEN
        ALTER TABLE interview_step
            ADD CONSTRAINT interview_step_interview_flow_id_fkey
            FOREIGN KEY (interview_flow_id) REFERENCES interview_flow(id)
            ON DELETE RESTRICT ON UPDATE RESTRICT;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'interview_step_interview_type_id_fkey') THEN
        ALTER TABLE interview_step
            ADD CONSTRAINT interview_step_interview_type_id_fkey
            FOREIGN KEY (interview_type_id) REFERENCES interview_type(id)
            ON DELETE RESTRICT ON UPDATE RESTRICT;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'application_position_id_fkey') THEN
        ALTER TABLE application
            ADD CONSTRAINT application_position_id_fkey
            FOREIGN KEY (position_id) REFERENCES position(id)
            ON DELETE RESTRICT ON UPDATE RESTRICT;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'application_candidate_id_fkey') THEN
        ALTER TABLE application
            ADD CONSTRAINT application_candidate_id_fkey
            FOREIGN KEY (candidate_id) REFERENCES candidate(id)
            ON DELETE RESTRICT ON UPDATE RESTRICT;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'application_status_id_fkey') THEN
        ALTER TABLE application
            ADD CONSTRAINT application_status_id_fkey
            FOREIGN KEY (status_id) REFERENCES application_status(id)
            ON DELETE RESTRICT ON UPDATE RESTRICT;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'interview_application_id_fkey') THEN
        ALTER TABLE interview
            ADD CONSTRAINT interview_application_id_fkey
            FOREIGN KEY (application_id) REFERENCES application(id)
            ON DELETE RESTRICT ON UPDATE RESTRICT;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'interview_interview_step_id_fkey') THEN
        ALTER TABLE interview
            ADD CONSTRAINT interview_interview_step_id_fkey
            FOREIGN KEY (interview_step_id) REFERENCES interview_step(id)
            ON DELETE RESTRICT ON UPDATE RESTRICT;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'interview_employee_id_fkey') THEN
        ALTER TABLE interview
            ADD CONSTRAINT interview_employee_id_fkey
            FOREIGN KEY (employee_id) REFERENCES employee(id)
            ON DELETE RESTRICT ON UPDATE RESTRICT;
    END IF;

    IF NOT EXISTS (SELECT 1 FROM pg_constraint WHERE conname = 'interview_result_id_fkey') THEN
        ALTER TABLE interview
            ADD CONSTRAINT interview_result_id_fkey
            FOREIGN KEY (result_id) REFERENCES interview_result(id)
            ON DELETE RESTRICT ON UPDATE RESTRICT;
    END IF;
END $$;

CREATE INDEX IF NOT EXISTS idx_education_candidate_id ON education(candidate_id);
CREATE INDEX IF NOT EXISTS idx_work_experience_candidate_id ON work_experience(candidate_id);
CREATE INDEX IF NOT EXISTS idx_resume_candidate_id ON resume(candidate_id);
CREATE INDEX IF NOT EXISTS idx_employee_company_id ON employee(company_id);
CREATE INDEX IF NOT EXISTS idx_employee_role_id ON employee(role_id);
CREATE INDEX IF NOT EXISTS idx_employee_company_id_is_active ON employee(company_id, is_active);
CREATE INDEX IF NOT EXISTS idx_position_company_id ON position(company_id);
CREATE INDEX IF NOT EXISTS idx_position_interview_flow_id ON position(interview_flow_id);
CREATE INDEX IF NOT EXISTS idx_position_status_id ON position(status_id);
CREATE INDEX IF NOT EXISTS idx_position_employment_type_id ON position(employment_type_id);
CREATE INDEX IF NOT EXISTS idx_position_is_visible_application_deadline ON position(is_visible, application_deadline);
CREATE INDEX IF NOT EXISTS idx_position_company_id_status_id_is_visible ON position(company_id, status_id, is_visible);
CREATE INDEX IF NOT EXISTS idx_interview_step_interview_flow_id ON interview_step(interview_flow_id);
CREATE INDEX IF NOT EXISTS idx_interview_step_interview_type_id ON interview_step(interview_type_id);
CREATE INDEX IF NOT EXISTS idx_application_position_id ON application(position_id);
CREATE INDEX IF NOT EXISTS idx_application_candidate_id ON application(candidate_id);
CREATE INDEX IF NOT EXISTS idx_application_status_id ON application(status_id);
CREATE INDEX IF NOT EXISTS idx_application_status_id_application_date ON application(status_id, application_date);
CREATE INDEX IF NOT EXISTS idx_application_candidate_id_status_id_application_date ON application(candidate_id, status_id, application_date);
CREATE INDEX IF NOT EXISTS idx_interview_application_id ON interview(application_id);
CREATE INDEX IF NOT EXISTS idx_interview_interview_step_id ON interview(interview_step_id);
CREATE INDEX IF NOT EXISTS idx_interview_employee_id ON interview(employee_id);
CREATE INDEX IF NOT EXISTS idx_interview_result_id ON interview(result_id);
CREATE INDEX IF NOT EXISTS idx_interview_employee_id_interview_date ON interview(employee_id, interview_date);
CREATE INDEX IF NOT EXISTS idx_interview_result_id_interview_date ON interview(result_id, interview_date);

INSERT INTO employee_role (code, description) VALUES
    ('recruiter', 'Gestiona el pipeline y la comunicacion con candidatos'),
    ('hiring_manager', 'Responsable de la posicion y decision final'),
    ('interviewer', 'Participa realizando entrevistas'),
    ('admin', 'Administra el sistema de seleccion')
ON CONFLICT (code) DO NOTHING;

INSERT INTO position_status (code, description) VALUES
    ('draft', 'Posicion en preparacion'),
    ('open', 'Posicion publicada y aceptando candidaturas'),
    ('on_hold', 'Posicion temporalmente pausada'),
    ('closed', 'Posicion cerrada')
ON CONFLICT (code) DO NOTHING;

INSERT INTO employment_type (code, description) VALUES
    ('full_time', 'Jornada completa'),
    ('part_time', 'Jornada parcial'),
    ('contract', 'Contrato temporal o por proyecto'),
    ('internship', 'Practicas'),
    ('temporary', 'Trabajo temporal')
ON CONFLICT (code) DO NOTHING;

INSERT INTO application_status (code, description) VALUES
    ('submitted', 'Candidatura enviada'),
    ('in_review', 'Candidatura en revision'),
    ('interviewing', 'Candidatura en fase de entrevistas'),
    ('offer', 'Oferta emitida'),
    ('hired', 'Candidatura contratada'),
    ('rejected', 'Candidatura rechazada'),
    ('withdrawn', 'Candidatura retirada')
ON CONFLICT (code) DO NOTHING;

INSERT INTO interview_result (code, description) VALUES
    ('pending', 'Entrevista pendiente de evaluacion'),
    ('passed', 'Entrevista superada'),
    ('failed', 'Entrevista no superada'),
    ('cancelled', 'Entrevista cancelada'),
    ('no_show', 'El candidato no asistio')
ON CONFLICT (code) DO NOTHING;

COMMIT;
