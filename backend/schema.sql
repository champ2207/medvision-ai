-- Reference PostgreSQL migration. Execute with a separate migration owner;
-- the runtime role must not own the tables, be superuser, or have BYPASSRLS.
CREATE TABLE clinics (id uuid PRIMARY KEY, name text NOT NULL, status text NOT NULL);
CREATE TABLE patients (id uuid PRIMARY KEY, clinic_id uuid NOT NULL REFERENCES clinics(id), display_name text NOT NULL, UNIQUE(clinic_id,id));
CREATE TABLE imaging_studies (id uuid PRIMARY KEY, clinic_id uuid NOT NULL, patient_id uuid NOT NULL, modality text NOT NULL, status text NOT NULL CHECK(status IN ('draft','review','reviewed')), created_at timestamptz DEFAULT now(), FOREIGN KEY (clinic_id,patient_id) REFERENCES patients(clinic_id,id));
CREATE TABLE reports (id uuid PRIMARY KEY, clinic_id uuid NOT NULL REFERENCES clinics(id), study_id uuid NOT NULL REFERENCES imaging_studies(id), ai_observations jsonb, clinician_comments text, approved_at timestamptz);
CREATE TABLE audit_events (id uuid PRIMARY KEY, clinic_id uuid REFERENCES clinics(id), actor_sub text NOT NULL, action text NOT NULL, created_at timestamptz NOT NULL DEFAULT now());
ALTER TABLE patients ENABLE ROW LEVEL SECURITY;
ALTER TABLE patients FORCE ROW LEVEL SECURITY;
ALTER TABLE imaging_studies ENABLE ROW LEVEL SECURITY;
ALTER TABLE imaging_studies FORCE ROW LEVEL SECURITY;
ALTER TABLE reports ENABLE ROW LEVEL SECURITY;
ALTER TABLE reports FORCE ROW LEVEL SECURITY;
CREATE POLICY patient_read ON patients FOR SELECT USING (clinic_id::text = current_setting('app.clinic_id',true) AND (current_setting('app.role',true) IN ('clinic_owner','clinic_admin','radiologist') OR (current_setting('app.role',true)='patient' AND id::text=current_setting('app.patient_id',true))));
CREATE POLICY study_read ON imaging_studies FOR SELECT USING (clinic_id::text=current_setting('app.clinic_id',true) AND (current_setting('app.role',true) IN ('clinic_owner','clinic_admin','radiologist') OR (current_setting('app.role',true)='patient' AND patient_id::text=current_setting('app.patient_id',true) AND status='reviewed')));
CREATE POLICY report_read ON reports FOR SELECT USING (clinic_id::text=current_setting('app.clinic_id',true) AND EXISTS (SELECT 1 FROM imaging_studies s WHERE s.id=reports.study_id AND s.clinic_id=reports.clinic_id) AND (current_setting('app.role',true)!='patient' OR approved_at IS NOT NULL));
-- Writes are deny-by-default. Design explicit operation-specific policies after security review.
