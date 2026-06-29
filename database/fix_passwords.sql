-- Script de correction des mots de passe
-- Admin@1234 → hash bcryptjs généré localement
-- Patient@1234 → hash bcryptjs généré localement

UPDATE utilisateurs 
SET password_hash = '$2a$12$uDtIt9ozBMyv.4ZA/sKxGO1aLCTRe9Um1BbdRoGF1s5YBp4UOFUpG'
WHERE email = 'admin@medirdv.com';

UPDATE utilisateurs 
SET password_hash = '$2a$12$ncL3e4s3/5d1jKrGBi5bb.xaGgJukzkMA/MNOb.0LrQIFnoZ57Ob6'
WHERE email = 'patient@medirdv.com';

SELECT email, password_hash, role FROM utilisateurs;
