-- =============================================================================
-- MediRDV — Script de migration (création des tables)
-- Compatible PostgreSQL 14+
-- =============================================================================
-- Exécution : psql -U postgres -d medirdv -f database/migrations.sql
-- =============================================================================

-- ─── Activation des extensions ───────────────────────────────────────────────
CREATE EXTENSION IF NOT EXISTS "pgcrypto";   -- Pour gen_random_uuid() si besoin

-- ─── Types énumérés ──────────────────────────────────────────────────────────

DO $$
BEGIN
  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'motif_absence') THEN
    CREATE TYPE motif_absence AS ENUM ('maladie', 'conges', 'formation', 'autre');
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'statut_rdv') THEN
    CREATE TYPE statut_rdv AS ENUM ('confirme', 'annule', 'termine');
  END IF;

  IF NOT EXISTS (SELECT 1 FROM pg_type WHERE typname = 'role_user') THEN
    CREATE TYPE role_user AS ENUM ('admin', 'patient');
  END IF;
END $$;

-- ─── Table : centres ─────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS centres (
  id          SERIAL          PRIMARY KEY,
  nom         VARCHAR(150)    NOT NULL,
  adresse     VARCHAR(255)    NOT NULL,
  contact     VARCHAR(50)     NOT NULL,
  created_at  TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
  updated_at  TIMESTAMPTZ     NOT NULL DEFAULT NOW()
);

COMMENT ON TABLE centres IS 'Établissements de santé (cliniques, hôpitaux, cabinets)';

-- ─── Table : specialites ─────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS specialites (
  id          SERIAL          PRIMARY KEY,
  nom         VARCHAR(100)    NOT NULL UNIQUE,
  description TEXT,
  created_at  TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
  updated_at  TIMESTAMPTZ     NOT NULL DEFAULT NOW()
);

COMMENT ON TABLE specialites IS 'Spécialités médicales (cardiologie, pédiatrie, etc.)';

-- ─── Table : utilisateurs ────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS utilisateurs (
  id            SERIAL          PRIMARY KEY,
  email         VARCHAR(150)    NOT NULL UNIQUE,
  password_hash VARCHAR(255)    NOT NULL,
  nom           VARCHAR(100),
  prenom        VARCHAR(100),
  role          role_user       NOT NULL DEFAULT 'patient',
  created_at    TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
  updated_at    TIMESTAMPTZ     NOT NULL DEFAULT NOW()
);

COMMENT ON TABLE utilisateurs IS 'Comptes utilisateurs authentifiés (admins et patients)';
CREATE INDEX IF NOT EXISTS idx_utilisateurs_email ON utilisateurs(email);

-- ─── Table : medecins ────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS medecins (
  id            SERIAL          PRIMARY KEY,
  nom           VARCHAR(100)    NOT NULL,
  prenom        VARCHAR(100)    NOT NULL,
  email         VARCHAR(150)    NOT NULL UNIQUE,
  telephone     VARCHAR(20),
  centre_id     INTEGER         NOT NULL REFERENCES centres(id)    ON DELETE RESTRICT,
  specialite_id INTEGER         NOT NULL REFERENCES specialites(id) ON DELETE RESTRICT,
  created_at    TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
  updated_at    TIMESTAMPTZ     NOT NULL DEFAULT NOW()
);

COMMENT ON TABLE medecins IS 'Praticiens rattachés à un centre et une spécialité';
CREATE INDEX IF NOT EXISTS idx_medecins_centre    ON medecins(centre_id);
CREATE INDEX IF NOT EXISTS idx_medecins_specialite ON medecins(specialite_id);

-- ─── Table : absences ────────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS absences (
  id          SERIAL          PRIMARY KEY,
  medecin_id  INTEGER         NOT NULL REFERENCES medecins(id) ON DELETE CASCADE,
  date_debut  TIMESTAMPTZ     NOT NULL,
  date_fin    TIMESTAMPTZ     NOT NULL,
  motif       motif_absence   NOT NULL DEFAULT 'autre',
  created_at  TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
  updated_at  TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
  CONSTRAINT chk_dates_absence CHECK (date_debut < date_fin)
);

COMMENT ON TABLE absences IS 'Périodes d''indisponibilité des médecins';
CREATE INDEX IF NOT EXISTS idx_absences_medecin ON absences(medecin_id);
CREATE INDEX IF NOT EXISTS idx_absences_periode ON absences(date_debut, date_fin);

-- ─── Table : rendezvous ──────────────────────────────────────────────────────

CREATE TABLE IF NOT EXISTS rendezvous (
  id              SERIAL          PRIMARY KEY,
  patient_nom     VARCHAR(150)    NOT NULL,
  patient_email   VARCHAR(150)    NOT NULL,
  medecin_id      INTEGER         NOT NULL REFERENCES medecins(id)    ON DELETE RESTRICT,
  centre_id       INTEGER         NOT NULL REFERENCES centres(id)     ON DELETE RESTRICT,
  utilisateur_id  INTEGER         REFERENCES utilisateurs(id)          ON DELETE SET NULL,
  date_heure      TIMESTAMPTZ     NOT NULL,
  statut          statut_rdv      NOT NULL DEFAULT 'confirme',
  motif_consult   TEXT,
  created_at      TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
  updated_at      TIMESTAMPTZ     NOT NULL DEFAULT NOW(),
  -- Un médecin ne peut avoir qu'un seul RDV confirmé par créneau
  CONSTRAINT uq_medecin_creneau UNIQUE (medecin_id, date_heure, statut)
);

COMMENT ON TABLE rendezvous IS 'Rendez-vous médicaux planifiés';
CREATE INDEX IF NOT EXISTS idx_rdv_medecin     ON rendezvous(medecin_id);
CREATE INDEX IF NOT EXISTS idx_rdv_centre      ON rendezvous(centre_id);
CREATE INDEX IF NOT EXISTS idx_rdv_patient     ON rendezvous(patient_email);
CREATE INDEX IF NOT EXISTS idx_rdv_date        ON rendezvous(date_heure);
CREATE INDEX IF NOT EXISTS idx_rdv_statut      ON rendezvous(statut);
CREATE INDEX IF NOT EXISTS idx_rdv_utilisateur ON rendezvous(utilisateur_id);

-- ─── Trigger : mise à jour automatique de updated_at ─────────────────────────

CREATE OR REPLACE FUNCTION update_updated_at_column()
RETURNS TRIGGER AS $$
BEGIN
  NEW.updated_at = NOW();
  RETURN NEW;
END;
$$ LANGUAGE plpgsql;

-- Application du trigger à toutes les tables
DO $$
DECLARE
  t TEXT;
BEGIN
  FOREACH t IN ARRAY ARRAY['centres', 'specialites', 'utilisateurs', 'medecins', 'absences', 'rendezvous']
  LOOP
    EXECUTE format(
      'DROP TRIGGER IF EXISTS trg_%1$s_updated_at ON %1$s;
       CREATE TRIGGER trg_%1$s_updated_at
       BEFORE UPDATE ON %1$s
       FOR EACH ROW EXECUTE FUNCTION update_updated_at_column();',
      t
    );
  END LOOP;
END $$;

-- =============================================================================
-- FIN DU SCRIPT DE MIGRATION
-- =============================================================================
