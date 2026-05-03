# Prompts para expansion del esquema de base de datos

## Objetivo

Expandir la base de datos del proyecto LTI (sistema de seguimiento de talento) usando Prisma Migrate, partiendo de un ERD en formato Mermaid y aplicando buenas practicas de modelado PostgreSQL.

---

## Prompt 1 - Convertir ERD Mermaid a SQL con buenas practicas

```text
Actua como un DBA experto en PostgreSQL.

A continuacion te proporciono un ERD en formato Mermaid. Conviertelo a un script SQL para PostgreSQL siguiendo estas reglas:

1. Usa tipos de datos PostgreSQL idiomaticos: SERIAL o BIGSERIAL para PKs, VARCHAR con longitud acotada, TEXT, NUMERIC(10,2), BOOLEAN, DATE, TIMESTAMPTZ.
2. Define todas las claves foraneas con ON DELETE y ON UPDATE explicitos (usa RESTRICT como default salvo que haya razon para CASCADE).
3. Aplica normalizacion hasta 3FN: identifica y extrae cualquier dato repetido o dependencia transitiva que no este en el ERD.
4. Anade indices para:
   - Todas las FKs
   - Columnas usadas habitualmente en filtros (status, email, is_active, application_date)
   - Columnas con alta selectividad que aparezcan en busquedas frecuentes
5. Anade restricciones CHECK donde tenga sentido semantico (ej. salary_min <= salary_max, score entre 0 y 100).
6. Anade comentarios SQL (COMMENT ON) en cada tabla explicando su proposito.
7. No uses mayusculas en nombres de tabla ni columna; usa snake_case.

ERD:
erDiagram
	 COMPANY {
		 int id PK
		 string name
	 }
	 EMPLOYEE {
		 int id PK
		 int company_id FK
		 string name
		 string email
		 string role
		 boolean is_active
	 }
	 POSITION {
		 int id PK
		 int company_id FK
		 int interview_flow_id FK
		 string title
		 text description
		 string status
		 boolean is_visible
		 string location
		 text job_description
		 text requirements
		 text responsibilities
		 numeric salary_min
		 numeric salary_max
		 string employment_type
		 text benefits
		 text company_description
		 date application_deadline
		 string contact_info
	 }
	 INTERVIEW_FLOW {
		 int id PK
		 string description
	 }
	 INTERVIEW_STEP {
		 int id PK
		 int interview_flow_id FK
		 int interview_type_id FK
		 string name
		 int order_index
	 }
	 INTERVIEW_TYPE {
		 int id PK
		 string name
		 text description
	 }
	 CANDIDATE {
		 int id PK
		 string firstName
		 string lastName
		 string email
		 string phone
		 string address
	 }
	 APPLICATION {
		 int id PK
		 int position_id FK
		 int candidate_id FK
		 date application_date
		 string status
		 text notes
	 }
	 INTERVIEW {
		 int id PK
		 int application_id FK
		 int interview_step_id FK
		 int employee_id FK
		 date interview_date
		 string result
		 int score
		 text notes
	 }

	 COMPANY ||--o{ EMPLOYEE : employs
	 COMPANY ||--o{ POSITION : offers
	 POSITION ||--|| INTERVIEW_FLOW : assigns
	 INTERVIEW_FLOW ||--o{ INTERVIEW_STEP : contains
	 INTERVIEW_STEP ||--|| INTERVIEW_TYPE : uses
	 POSITION ||--o{ APPLICATION : receives
	 CANDIDATE ||--o{ APPLICATION : submits
	 APPLICATION ||--o{ INTERVIEW : has
	 INTERVIEW ||--|| INTERVIEW_STEP : consists_of
	 EMPLOYEE ||--o{ INTERVIEW : conducts

Devuelve unicamente el script SQL completo, listo para ejecutar en PostgreSQL.
```

---

## Prompt 2 - Analizar schema.prisma existente y planificar la expansion

```text
Actua como un arquitecto de software experto en Prisma ORM y PostgreSQL.

Tengo una aplicacion Node.js/TypeScript con Prisma. Te proporciono:

A) El schema.prisma actual:
// This is your Prisma schema file,
// learn more about it in the docs: https://pris.ly/d/prisma-schema

// Looking for ways to speed up your queries, or scale easily with your serverless or edge functions?
// Try Prisma Accelerate: https://pris.ly/cli/accelerate-init

generator client {
  provider      = "prisma-client-js"
  binaryTargets = ["native", "debian-openssl-3.0.x"]
}

datasource db {
  provider = "postgresql"
  url      = env("DATABASE_URL")
}

model Candidate {
  id                Int               @id @default(autoincrement())
  firstName         String            @db.VarChar(100)
  lastName          String            @db.VarChar(100)
  email             String            @unique @db.VarChar(255)
  phone             String?           @db.VarChar(15)
  address           String?           @db.VarChar(100)
  educations        Education[]
  workExperiences   WorkExperience[]
  resumes           Resume[]
}

model Education {
  id            Int       @id @default(autoincrement())
  institution   String    @db.VarChar(100)
  title         String    @db.VarChar(250)
  startDate     DateTime
  endDate       DateTime?
  candidateId   Int
  candidate     Candidate @relation(fields: [candidateId], references: [id])
}

model WorkExperience {
  id          Int       @id @default(autoincrement())
  company     String    @db.VarChar(100)
  position    String    @db.VarChar(100)
  description String?   @db.VarChar(200)
  startDate   DateTime
  endDate     DateTime?
  candidateId Int
  candidate   Candidate @relation(fields: [candidateId], references: [id])
}

model Resume {
  id          Int       @id @default(autoincrement())
  filePath    String    @db.VarChar(500)
  fileType    String    @db.VarChar(50)
  uploadDate  DateTime
  candidateId Int
  candidate   Candidate @relation(fields: [candidateId], references: [id])
}

B) El script SQL con las nuevas entidades que debo anadir:
-- CreateTable
CREATE TABLE "Candidate" (
    "id" SERIAL NOT NULL,
    "firstName" VARCHAR(100) NOT NULL,
    "lastName" VARCHAR(100) NOT NULL,
    "email" VARCHAR(255) NOT NULL,
    "phone" VARCHAR(15),
    "address" VARCHAR(100),

    CONSTRAINT "Candidate_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Education" (
    "id" SERIAL NOT NULL,
    "institution" VARCHAR(100) NOT NULL,
    "title" VARCHAR(250) NOT NULL,
    "startDate" TIMESTAMP(3) NOT NULL,
    "endDate" TIMESTAMP(3),
    "candidateId" INTEGER NOT NULL,

    CONSTRAINT "Education_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "WorkExperience" (
    "id" SERIAL NOT NULL,
    "company" VARCHAR(100) NOT NULL,
    "position" VARCHAR(100) NOT NULL,
    "description" VARCHAR(200),
    "startDate" TIMESTAMP(3) NOT NULL,
    "endDate" TIMESTAMP(3),
    "candidateId" INTEGER NOT NULL,

    CONSTRAINT "WorkExperience_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "Resume" (
    "id" SERIAL NOT NULL,
    "filePath" VARCHAR(500) NOT NULL,
    "fileType" VARCHAR(50) NOT NULL,
    "uploadDate" TIMESTAMP(3) NOT NULL,
    "candidateId" INTEGER NOT NULL,

    CONSTRAINT "Resume_pkey" PRIMARY KEY ("id")
);

-- CreateIndex
CREATE UNIQUE INDEX "Candidate_email_key" ON "Candidate"("email");

-- AddForeignKey
ALTER TABLE "Education" ADD CONSTRAINT "Education_candidateId_fkey" FOREIGN KEY ("candidateId") REFERENCES "Candidate"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "WorkExperience" ADD CONSTRAINT "WorkExperience_candidateId_fkey" FOREIGN KEY ("candidateId") REFERENCES "Candidate"("id") ON DELETE RESTRICT ON UPDATE CASCADE;

-- AddForeignKey
ALTER TABLE "Resume" ADD CONSTRAINT "Resume_candidateId_fkey" FOREIGN KEY ("candidateId") REFERENCES "Candidate"("id") ON DELETE RESTRICT ON UPDATE CASCADE;


Analiza ambos y responde sin generar codigo aun:

1. Que modelos del schema.prisma actual hay que modificar para alinearlos con el SQL? Lista solo los cambios de campo.
2. Que modelos nuevos hay que anadir? Listalos con sus relaciones.
3. Hay conflictos o inconsistencias entre el modelo actual y el nuevo SQL (nombres de tabla, tipos, constraints)?
4. Que indices del SQL se deben expresar como @@index en Prisma?
```

---

## Prompt 3 - Generar el schema.prisma actualizado

```text
Actua como un experto en Prisma ORM v5.

Basandote en el analisis previo, genera el fichero schema.prisma completo y actualizado que:

1. Conserva los modelos existentes (Candidate, Education, WorkExperience, Resume) adaptandolos si el analisis detecto inconsistencias.
2. Anade los nuevos modelos: Company, Employee, Position, InterviewFlow, InterviewStep, InterviewType, Application, Interview.
3. Sigue estas convenciones:
   - Nombres de modelo en PascalCase singular
   - Nombres de campo en camelCase
   - Mapea tabla y columna real con @map y @@map en snake_case para coincidir con el SQL
   - Usa @db.VarChar(n) donde el SQL define VARCHAR(n)
   - Usa @db.Text para TEXT
   - Usa Decimal para NUMERIC
   - Usa DateTime @db.Date para campos DATE
4. Incluye @@index para cada FK y para los campos de filtro frecuente identificados antes.
5. Incluye relaciones bidireccionales correctas en todos los modelos.
6. El bloque datasource y generator deben quedar intactos (provider = "postgresql", url = env("DATABASE_URL")).

Devuelve el fichero schema.prisma completo.
```


---

## Prompt 4 - Generar la migracion SQL de Prisma

```text
Actua como un experto en Prisma Migrate y PostgreSQL.

Tengo el siguiente schema.prisma actualizado:
// This is your Prisma schema file,
// learn more about it in the docs: https://pris.ly/d/prisma-schema

// Looking for ways to speed up your queries, or scale easily with your serverless or edge functions?
// Try Prisma Accelerate: https://pris.ly/cli/accelerate-init

generator client {
  provider      = "prisma-client-js"
  binaryTargets = ["native", "debian-openssl-3.0.x"]
}

datasource db {
  provider = "postgresql"
  url      = env("DATABASE_URL")
}

model Company {
  id          Int        @id @default(autoincrement())
  name        String     @unique @db.VarChar(255)
  description String?    @db.Text
  employees   Employee[]
  positions   Position[]

  @@map("company")
}

model EmployeeRole {
  id          Int        @id @default(autoincrement())
  code        String     @unique @db.VarChar(50)
  description String?    @db.Text
  employees   Employee[]

  @@map("employee_role")
}

model PositionStatus {
  id          Int        @id @default(autoincrement())
  code        String     @unique @db.VarChar(30)
  description String?    @db.Text
  positions   Position[]

  @@map("position_status")
}

model EmploymentType {
  id          Int        @id @default(autoincrement())
  code        String     @unique @db.VarChar(30)
  description String?    @db.Text
  positions   Position[]

  @@map("employment_type")
}

model ApplicationStatus {
  id           Int           @id @default(autoincrement())
  code         String        @unique @db.VarChar(30)
  description  String?       @db.Text
  applications Application[]

  @@map("application_status")
}

model InterviewResult {
  id          Int         @id @default(autoincrement())
  code        String      @unique @db.VarChar(30)
  description String?     @db.Text
  interviews  Interview[]

  @@map("interview_result")
}

model InterviewFlow {
  id             Int             @id @default(autoincrement())
  description    String          @db.Text
  position       Position?
  interviewSteps InterviewStep[]

  @@map("interview_flow")
}

model InterviewType {
  id             Int             @id @default(autoincrement())
  name           String          @unique @db.VarChar(100)
  description    String?         @db.Text
  interviewSteps InterviewStep[]

  @@map("interview_type")
}

model Candidate {
  id              Int              @id @default(autoincrement())
  firstName       String           @map("first_name") @db.VarChar(100)
  lastName        String           @map("last_name") @db.VarChar(100)
  email           String           @unique @db.VarChar(255)
  phone           String?          @db.VarChar(15)
  address         String?          @db.VarChar(100)
  educations      Education[]
  workExperiences WorkExperience[]
  resumes         Resume[]
  applications    Application[]

  @@map("candidate")
}

model Education {
  id          Int       @id @default(autoincrement())
  institution String    @db.VarChar(100)
  title       String    @db.VarChar(250)
  startDate   DateTime  @map("start_date") @db.Timestamp(3)
  endDate     DateTime? @map("end_date") @db.Timestamp(3)
  candidateId Int       @map("candidate_id")
  candidate   Candidate @relation(fields: [candidateId], references: [id], onDelete: Restrict, onUpdate: Cascade)

  @@index([candidateId])
  @@map("education")
}

model WorkExperience {
  id          Int       @id @default(autoincrement())
  company     String    @db.VarChar(100)
  position    String    @db.VarChar(100)
  description String?   @db.VarChar(200)
  startDate   DateTime  @map("start_date") @db.Timestamp(3)
  endDate     DateTime? @map("end_date") @db.Timestamp(3)
  candidateId Int       @map("candidate_id")
  candidate   Candidate @relation(fields: [candidateId], references: [id], onDelete: Restrict, onUpdate: Cascade)

  @@index([candidateId])
  @@map("work_experience")
}

model Resume {
  id          Int       @id @default(autoincrement())
  filePath    String    @map("file_path") @db.VarChar(500)
  fileType    String    @map("file_type") @db.VarChar(50)
  uploadDate  DateTime  @map("upload_date") @db.Timestamp(3)
  candidateId Int       @map("candidate_id")
  candidate   Candidate @relation(fields: [candidateId], references: [id], onDelete: Restrict, onUpdate: Cascade)

  @@index([candidateId])
  @@map("resume")
}

model Employee {
  id          Int         @id @default(autoincrement())
  companyId   Int         @map("company_id")
  roleId      Int         @map("role_id")
  name        String      @db.VarChar(150)
  email       String      @db.VarChar(255)
  isActive    Boolean     @default(true) @map("is_active")
  company     Company     @relation(fields: [companyId], references: [id], onDelete: Restrict, onUpdate: Restrict)
  role        EmployeeRole @relation(fields: [roleId], references: [id], onDelete: Restrict, onUpdate: Restrict)
  interviews  Interview[]

  @@unique([companyId, email])
  @@index([companyId])
  @@index([roleId])
  @@index([companyId, isActive])
  @@map("employee")
}

model Position {
  id                  Int             @id @default(autoincrement())
  companyId           Int             @map("company_id")
  interviewFlowId     Int             @unique @map("interview_flow_id")
  statusId            Int             @map("status_id")
  employmentTypeId    Int             @map("employment_type_id")
  title               String          @db.VarChar(200)
  description         String?         @db.Text
  isVisible           Boolean         @default(true) @map("is_visible")
  location            String?         @db.VarChar(150)
  jobDescription      String?         @map("job_description") @db.Text
  requirements        String?         @db.Text
  responsibilities    String?         @db.Text
  salaryMin           Decimal?        @map("salary_min") @db.Decimal(10, 2)
  salaryMax           Decimal?        @map("salary_max") @db.Decimal(10, 2)
  benefits            String?         @db.Text
  applicationDeadline DateTime?       @map("application_deadline") @db.Date
  contactInfo         String?         @map("contact_info") @db.VarChar(255)
  company             Company         @relation(fields: [companyId], references: [id], onDelete: Restrict, onUpdate: Restrict)
  interviewFlow       InterviewFlow   @relation(fields: [interviewFlowId], references: [id], onDelete: Restrict, onUpdate: Restrict)
  status              PositionStatus  @relation(fields: [statusId], references: [id], onDelete: Restrict, onUpdate: Restrict)
  employmentType      EmploymentType  @relation(fields: [employmentTypeId], references: [id], onDelete: Restrict, onUpdate: Restrict)
  applications        Application[]

  @@index([companyId])
  @@index([interviewFlowId])
  @@index([statusId])
  @@index([employmentTypeId])
  @@index([isVisible, applicationDeadline])
  @@index([companyId, statusId, isVisible])
  @@map("position")
}

model InterviewStep {
  id              Int           @id @default(autoincrement())
  interviewFlowId Int           @map("interview_flow_id")
  interviewTypeId Int           @map("interview_type_id")
  name            String        @db.VarChar(150)
  orderIndex      Int           @map("order_index")
  interviewFlow   InterviewFlow @relation(fields: [interviewFlowId], references: [id], onDelete: Restrict, onUpdate: Restrict)
  interviewType   InterviewType @relation(fields: [interviewTypeId], references: [id], onDelete: Restrict, onUpdate: Restrict)
  interviews      Interview[]

  @@unique([interviewFlowId, orderIndex])
  @@index([interviewFlowId])
  @@index([interviewTypeId])
  @@map("interview_step")
}

model Application {
  id              Int               @id @default(autoincrement())
  positionId      Int               @map("position_id")
  candidateId     Int               @map("candidate_id")
  statusId        Int               @map("status_id")
  applicationDate DateTime          @default(now()) @map("application_date") @db.Date
  notes           String?           @db.Text
  position        Position          @relation(fields: [positionId], references: [id], onDelete: Restrict, onUpdate: Restrict)
  candidate       Candidate         @relation(fields: [candidateId], references: [id], onDelete: Restrict, onUpdate: Restrict)
  status          ApplicationStatus @relation(fields: [statusId], references: [id], onDelete: Restrict, onUpdate: Restrict)
  interviews      Interview[]

  @@unique([positionId, candidateId])
  @@index([positionId])
  @@index([candidateId])
  @@index([statusId])
  @@index([statusId, applicationDate])
  @@index([candidateId, statusId, applicationDate])
  @@map("application")
}

model Interview {
  id              Int             @id @default(autoincrement())
  applicationId   Int             @map("application_id")
  interviewStepId Int             @map("interview_step_id")
  employeeId      Int             @map("employee_id")
  resultId        Int             @map("result_id")
  interviewDate   DateTime        @map("interview_date") @db.Timestamptz(3)
  score           Int?            @db.SmallInt
  notes           String?         @db.Text
  application     Application     @relation(fields: [applicationId], references: [id], onDelete: Restrict, onUpdate: Restrict)
  interviewStep   InterviewStep   @relation(fields: [interviewStepId], references: [id], onDelete: Restrict, onUpdate: Restrict)
  employee        Employee        @relation(fields: [employeeId], references: [id], onDelete: Restrict, onUpdate: Restrict)
  result          InterviewResult @relation(fields: [resultId], references: [id], onDelete: Restrict, onUpdate: Restrict)

  @@unique([applicationId, interviewStepId])
  @@index([applicationId])
  @@index([interviewStepId])
  @@index([employeeId])
  @@index([resultId])
  @@index([employeeId, interviewDate])
  @@index([resultId, interviewDate])
  @@map("interview")
}

Y el siguiente estado actual de la base de datos (tablas que ya existen):
- candidate (id, firstName, lastName, email, phone, address)
- education (id, institution, title, startDate, endDate, candidateId)
- work_experience (id, company, position, description, startDate, endDate, candidateId)
- resume (id, filePath, fileType, uploadDate, candidateId)

Genera el script SQL de migracion que:
1. Crea todas las tablas nuevas en el orden correcto (respetando dependencias de FK).
2. No modifica ni elimina las tablas existentes salvo que sea imprescindible para la integridad referencial.
3. Anade todos los indices definidos en el schema.
4. Anade todas las constraints CHECK.
5. Es idempotente: usa CREATE TABLE IF NOT EXISTS e IF NOT EXISTS en indices.
6. Incluye una seccion de rollback comentada al final (DROP TABLE en orden inverso).

Este script se guardara en backend/prisma/migrations/<timestamp>_expand_schema/migration.sql
Devuelve solo el SQL, sin explicaciones adicionales.
```
---
