-- =============================================================================
-- MediRDV — Données de test (seed) — GUINÉE / CONAKRY
-- À exécuter APRÈS migrations.sql
-- =============================================================================
-- ⚠️  USAGE : Tests et développement uniquement — NE PAS utiliser en production
-- =============================================================================

-- ─── Nettoyage (reset dans le bon ordre pour respecter les FK) ───────────────

TRUNCATE TABLE rendezvous  RESTART IDENTITY CASCADE;
TRUNCATE TABLE absences    RESTART IDENTITY CASCADE;
TRUNCATE TABLE medecins    RESTART IDENTITY CASCADE;
TRUNCATE TABLE utilisateurs RESTART IDENTITY CASCADE;
TRUNCATE TABLE specialites RESTART IDENTITY CASCADE;
TRUNCATE TABLE centres     RESTART IDENTITY CASCADE;

-- =============================================================================
-- ─── Centres médicaux (établissements guinéens réels) ────────────────────────
-- =============================================================================

INSERT INTO centres (nom, adresse, contact) VALUES
  ('Hôpital National Donka',           'Quartier Donka, Commune de Dixinn, Conakry',           '+224 622 00 10 10'),
  ('Hôpital Ignace Deen',              'Boulevard du Commerce, Kaloum, Conakry',                '+224 622 00 20 20'),
  ('Clinique Pasteur de Conakry',      'Avenue de la République, Kaloum, Conakry',              '+224 628 33 44 55'),
  ('Centre de Santé de Ratoma',        'Quartier Bambeto, Commune de Ratoma, Conakry',          '+224 624 55 66 77'),
  ('Hôpital Préfectoral de Kindia',    'Centre-ville, Kindia, Guinée',                          '+224 621 11 22 33'),
  ('Centre Médical de Labé',           'Quartier Tata, Labé, Moyenne-Guinée',                   '+224 625 44 55 66'),
  ('Hôpital Régional de Kankan',       'Avenue Sékou Touré, Kankan, Haute-Guinée',              '+224 623 77 88 99'),
  ('Clinique Ambroise Paré Conakry',   'Cité Chemin de Fer, Matam, Conakry',                    '+224 620 12 34 56')
ON CONFLICT DO NOTHING;

-- =============================================================================
-- ─── Spécialités médicales ───────────────────────────────────────────────────
-- =============================================================================

INSERT INTO specialites (nom, description) VALUES
  ('Médecine générale',    'Suivi médical global, consultations de premier recours'),
  ('Cardiologie',          'Diagnostic et traitement des maladies cardiovasculaires'),
  ('Pédiatrie',            'Médecine dédiée aux nourrissons, enfants et adolescents'),
  ('Dermatologie',         'Traitement des affections cutanées, dermatoses et allergies'),
  ('Gynécologie',          'Santé de la femme, suivi gynécologique et obstétrical'),
  ('Neurologie',           'Diagnostic et traitement des maladies du système nerveux'),
  ('Ophtalmologie',        'Soins et chirurgie des yeux'),
  ('Orthopédie',           'Traitement des affections de l''appareil locomoteur'),
  ('Infectiologie',        'Diagnostic et traitement des maladies infectieuses (paludisme, typhoïde, etc.)'),
  ('Endocrinologie',       'Maladies hormonales : diabète, thyroïde, etc.')
ON CONFLICT (nom) DO NOTHING;

-- =============================================================================
-- ─── Utilisateurs ────────────────────────────────────────────────────────────
-- Admin@1234  → $2a$12$uDtIt9ozBMyv.4ZA/sKxGO1aLCTRe9Um1BbdRoGF1s5YBp4UOFUpG
-- Patient@1234 → $2a$12$ncL3e4s3/5d1jKrGBi5bb.xaGgJukzkMA/MNOb.0LrQIFnoZ57Ob6
-- =============================================================================

INSERT INTO utilisateurs (email, password_hash, nom, prenom, role) VALUES
  (
    'admin@medirdv.com',
    '$2a$12$uDtIt9ozBMyv.4ZA/sKxGO1aLCTRe9Um1BbdRoGF1s5YBp4UOFUpG',
    'Diallo',
    'Ibrahima',
    'admin'
  ),
  (
    'patient@medirdv.com',
    '$2a$12$ncL3e4s3/5d1jKrGBi5bb.xaGgJukzkMA/MNOb.0LrQIFnoZ57Ob6',
    'Camara',
    'Fatoumata',
    'patient'
  ),
  (
    'patient2@medirdv.com',
    '$2a$12$ncL3e4s3/5d1jKrGBi5bb.xaGgJukzkMA/MNOb.0LrQIFnoZ57Ob6',
    'Barry',
    'Mamadou',
    'patient'
  )
ON CONFLICT (email) DO UPDATE SET password_hash = EXCLUDED.password_hash;

-- =============================================================================
-- ─── Médecins (noms et prénoms guinéens authentiques) ────────────────────────
-- =============================================================================

INSERT INTO medecins (nom, prenom, email, telephone, centre_id, specialite_id) VALUES

  -- ── Hôpital National Donka (centre_id=1) ─────────────────────────────────
  ('Diallo',     'Mamadou',    'dr.mamadou.diallo@donka.gn',     '+224 621 10 11 12', 1, 1),  -- Méd. générale
  ('Kouyaté',    'Sékou',      'dr.sekou.kouyate@donka.gn',      '+224 621 10 13 14', 1, 2),  -- Cardiologie
  ('Bah',        'Kadiatou',   'dr.kadiatou.bah@donka.gn',       '+224 621 10 15 16', 1, 5),  -- Gynécologie
  ('Condé',      'Alpha',      'dr.alpha.conde@donka.gn',        '+224 621 10 17 18', 1, 9),  -- Infectiologie

  -- ── Hôpital Ignace Deen (centre_id=2) ────────────────────────────────────
  ('Touré',      'Fatoumata',  'dr.fatoumata.toure@igdeen.gn',   '+224 622 20 11 12', 2, 3),  -- Pédiatrie
  ('Sylla',      'Oumar',      'dr.oumar.sylla@igdeen.gn',       '+224 622 20 13 14', 2, 6),  -- Neurologie
  ('Barry',      'Aissatou',   'dr.aissatou.barry@igdeen.gn',    '+224 622 20 15 16', 2, 4),  -- Dermatologie
  ('Camara',     'Aboubacar',  'dr.aboubacar.camara@igdeen.gn',  '+224 622 20 17 18', 2, 8),  -- Orthopédie

  -- ── Clinique Pasteur Conakry (centre_id=3) ────────────────────────────────
  ('Keïta',      'Mariama',    'dr.mariama.keita@pasteur.gn',    '+224 628 30 11 12', 3, 1),  -- Méd. générale
  ('Soumah',     'Thierno',    'dr.thierno.soumah@pasteur.gn',   '+224 628 30 13 14', 3, 2),  -- Cardiologie
  ('Bangoura',   'Hawa',       'dr.hawa.bangoura@pasteur.gn',    '+224 628 30 15 16', 3, 7),  -- Ophtalmologie
  ('Traoré',     'Lansana',    'dr.lansana.traore@pasteur.gn',   '+224 628 30 17 18', 3, 10), -- Endocrinologie

  -- ── Centre de Santé de Ratoma (centre_id=4) ──────────────────────────────
  ('Konaté',     'Aminata',    'dr.aminata.konate@ratoma.gn',    '+224 624 40 11 12', 4, 1),  -- Méd. générale
  ('Baldé',      'Ibrahima',   'dr.ibrahima.balde@ratoma.gn',    '+224 624 40 13 14', 4, 3),  -- Pédiatrie
  ('Sow',        'Nènè',       'dr.nene.sow@ratoma.gn',          '+224 624 40 15 16', 4, 5),  -- Gynécologie

  -- ── Hôpital Préfectoral de Kindia (centre_id=5) ──────────────────────────
  ('Guilavogui', 'Fodé',       'dr.fode.guilavogui@kindia.gn',   '+224 621 50 11 12', 5, 1),  -- Méd. générale
  ('Millimono',  'Safiatou',   'dr.safiatou.millimono@kindia.gn','+224 621 50 13 14', 5, 9),  -- Infectiologie

  -- ── Centre Médical de Labé (centre_id=6) ─────────────────────────────────
  ('Diallo',     'Boubacar',   'dr.boubacar.diallo@labe.gn',     '+224 625 60 11 12', 6, 1),  -- Méd. générale
  ('Bah',        'Aminata',    'dr.aminata.bah@labe.gn',         '+224 625 60 13 14', 6, 3),  -- Pédiatrie

  -- ── Hôpital Régional de Kankan (centre_id=7) ─────────────────────────────
  ('Camara',     'Elhadj',     'dr.elhadj.camara@kankan.gn',     '+224 623 70 11 12', 7, 2),  -- Cardiologie
  ('Kouyaté',    'Hadja',      'dr.hadja.kouyate@kankan.gn',     '+224 623 70 13 14', 7, 9),  -- Infectiologie

  -- ── Clinique Ambroise Paré (centre_id=8) ─────────────────────────────────
  ('Touré',      'Mory',       'dr.mory.toure@ambpare.gn',       '+224 620 80 11 12', 8, 4),  -- Dermatologie
  ('Diallo',     'Binta',      'dr.binta.diallo@ambpare.gn',     '+224 620 80 13 14', 8, 6)   -- Neurologie

ON CONFLICT (email) DO NOTHING;

-- =============================================================================
-- ─── Absences de médecins ────────────────────────────────────────────────────
-- =============================================================================

INSERT INTO absences (medecin_id, date_debut, date_fin, motif) VALUES
  -- Dr. Mamadou Diallo (id=1) en congés
  (1, NOW() + INTERVAL '5 days',  NOW() + INTERVAL '12 days', 'conges'),
  -- Dr. Sékou Kouyaté (id=2) en maladie
  (2, NOW() + INTERVAL '1 day',   NOW() + INTERVAL '3 days',  'maladie'),
  -- Dr. Aboubacar Camara (id=8) en formation
  (8, NOW() + INTERVAL '7 days',  NOW() + INTERVAL '8 days',  'formation'),
  -- Dr. Thierno Soumah (id=10) en congés
  (10, NOW() + INTERVAL '3 days', NOW() + INTERVAL '10 days', 'conges')
ON CONFLICT DO NOTHING;

-- =============================================================================
-- ─── Rendez-vous d'exemple ───────────────────────────────────────────────────
-- =============================================================================

INSERT INTO rendezvous (patient_nom, patient_email, medecin_id, centre_id, date_heure, statut, motif_consult, utilisateur_id) VALUES

  -- RDV de Fatoumata Camara (patient@medirdv.com, id=2)
  ('Camara Fatoumata', 'patient@medirdv.com',  7,  2, NOW() + INTERVAL '2 days'  + INTERVAL '9 hours',  'confirme', 'Consultation dermatologie',         2),
  ('Camara Fatoumata', 'patient@medirdv.com',  6,  2, NOW() + INTERVAL '4 days'  + INTERVAL '10 hours', 'confirme', 'Suivi neurologique',                2),
  ('Camara Fatoumata', 'patient@medirdv.com',  3,  1, NOW() - INTERVAL '5 days'  + INTERVAL '9 hours',  'termine',  'Bilan gynécologique annuel',        2),

  -- RDV de Mamadou Barry (patient2@medirdv.com, id=3)
  ('Barry Mamadou',    'patient2@medirdv.com', 10, 3, NOW() + INTERVAL '1 day'   + INTERVAL '11 hours', 'confirme', 'Contrôle cardiaque',                3),
  ('Barry Mamadou',    'patient2@medirdv.com', 4,  1, NOW() - INTERVAL '2 days'  + INTERVAL '8 hours',  'termine',  'Traitement paludisme',              3),

  -- Autres patients anonymes (noms guinéens)
  ('Diallo Thierno',   'thierno.diallo@gmail.com',    2,  1, NOW() + INTERVAL '1 day'  + INTERVAL '14 hours', 'confirme', 'Douleurs thoraciques',      NULL),
  ('Sylla Kadija',     'kadija.sylla@gmail.com',      5,  2, NOW() + INTERVAL '3 days' + INTERVAL '9 hours',  'confirme', 'Consultation pédiatrique',  NULL),
  ('Konaté Seydou',   'seydou.konate@gmail.com',     13, 4, NOW() + INTERVAL '2 days' + INTERVAL '15 hours', 'confirme', 'Fièvre et fatigue',         NULL),
  ('Bah Mariama',      'mariama.bah@gmail.com',       15, 4, NOW() + INTERVAL '5 days' + INTERVAL '10 hours', 'confirme', 'Suivi grossesse',           NULL),
  ('Traoré Oumar',     'oumar.traore@gmail.com',      17, 5, NOW() + INTERVAL '6 days' + INTERVAL '8 hours',  'annule',   'Consultation annulée',      NULL)

ON CONFLICT DO NOTHING;

-- =============================================================================
-- RÉSUMÉ DES COMPTES DE TEST
-- =============================================================================
-- 🔐 Admin   : admin@medirdv.com     / Admin@1234   (Ibrahima Diallo)
-- 🔐 Patient : patient@medirdv.com   / Patient@1234  (Fatoumata Camara)
-- 🔐 Patient : patient2@medirdv.com  / Patient@1234  (Mamadou Barry)
-- =============================================================================
-- 📊 Données guinéennes :
--    8 centres médicaux (Conakry, Kindia, Labé, Kankan)
--   10 spécialités médicales
--   23 médecins avec noms guinéens authentiques
--    4 absences planifiées
--   10 rendez-vous d'exemple
-- =============================================================================
