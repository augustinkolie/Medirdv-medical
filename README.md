# 🏥 MediRDV — Application de Prise de Rendez-vous Médical

> Mini-application fullstack permettant la gestion des centres médicaux, des spécialités, des médecins et la prise de rendez-vous en ligne.

---

## 📋 Table des matières

1. [Aperçu du projet](#aperçu-du-projet)
2. [Fonctionnalités](#fonctionnalités)
3. [Choix techniques](#choix-techniques)
4. [Architecture et structure](#architecture-et-structure)
5. [Guide d'installation et d'exécution locale](#guide-dinstallation-et-dexécution-locale)
6. [Comptes de test](#comptes-de-test)

---

## 🎯 Aperçu du projet

MediRDV est une plateforme de prise de rendez-vous médical conçue pour simplifier la mise en relation entre les patients et les praticiens de santé. Le système prend en charge l'intégralité du flux de réservation tout en gérant de manière dynamique les indisponibilités et absences du personnel médical.

🔗 **Application déployée :** [Lien vers l'application déployée (ex: Vercel/Render) à insérer ici]
🔗 **Dépôt Git :** [Lien vers le dépôt Git à insérer ici]

---

## ✨ Fonctionnalités

### 🩺 Prise de rendez-vous (Parcours Patient)
1. **Choix du centre médical** : L'utilisateur peut parcourir et sélectionner un centre de santé.
2. **Sélection de la spécialité** : Affichage dynamique des spécialités disponibles dans le centre choisi.
3. **Choix du médecin** : Filtrage automatique des médecins selon la spécialité et le centre sélectionnés.
4. **Réservation** : Sélection d'un créneau horaire. Les créneaux déjà réservés et les absences du médecin sont automatiquement bloqués et exclus.

### 🏥 Gestion des entités (Espace Administration)
- **Centres médicaux** : Création, lecture, modification et suppression (CRUD). Chaque centre a un nom, une adresse et un contact.
- **Spécialités médicales** : Gestion des spécialités rattachées aux médecins.
- **Médecins** : Ajout et gestion du personnel médical (nom, prénom, email, spécialité, centre d'affectation).
- **Absences** : Déclaration des absences (maladie, congés, autre). **Le moteur de réservation bloque automatiquement les créneaux affectés par ces absences.**
- **Rendez-vous** : Tableau de bord de suivi avec possibilité de confirmer ou d'annuler les rendez-vous pris par les patients.

---

## 🛠 Choix techniques

| Couche | Technologie choisie | Justification |
|---|---|---|
| **Frontend** | **Angular 17** | Utilisation des dernières nouveautés d'Angular (Standalone Components, Signals, Control Flow `@if/@for`) pour une application réactive, moderne et zoneless. |
| **Backend** | **Node.js + Express.js** | Stack performante pour développer une API REST robuste, asynchrone et facile à maintenir. |
| **Base de données** | **PostgreSQL** | SGBD relationnel fiable, idéal pour modéliser les contraintes strictes du domaine médical (unicité des créneaux, intégrité référentielle). |
| **ORM** | **Prisma** | Mapping objet-relationnel offrant un typage strict avec TypeScript, garantissant la sécurité des requêtes SQL. |
| **Sécurité** | **JWT (JSON Web Token)** | Mécanisme d'authentification robuste pour sécuriser l'API et distinguer les espaces Patient et Administration. |

---

## 📁 Architecture et structure

L'application est architecturée autour d'un monorepo contenant le client, le serveur et les scripts de base de données :

```text
medirdv/
├── app-medical/       # FRONTEND : Application Angular
├── backend/           # BACKEND : API REST Node.js (Express, Prisma)
├── database/          # SCRIPTS SQL : Fichiers de migration et de seed
└── README.md
```

---

## 🚀 Guide d'installation et d'exécution locale

### 1. Prérequis
- **Node.js** (v18+) et **npm**
- **Angular CLI** (v17+) : `npm install -g @angular/cli`
- **PostgreSQL** (v14+) installé et en cours d'exécution

### 2. Base de données
1. Ouvrez votre terminal SQL (ex: `psql -U postgres`) et créez la base de données :
   ```sql
   CREATE DATABASE medirdv;
   \c medirdv
   ```
2. Appliquez le schéma de la base de données :
   ```bash
   psql -U postgres -d medirdv -f database/migrations.sql
   ```
3. Chargez le jeu de données d'exemple pour tester l'application :
   ```bash
   psql -U postgres -d medirdv -f database/seed.sql
   ```

### 3. Backend (API)
1. Naviguez dans le dossier `backend/` :
   ```bash
   cd backend
   npm install
   ```
2. Créez un fichier `.env` à la racine de `backend/` et configurez vos variables :
   ```env
   PORT=3000
   DATABASE_URL="postgresql://votre_user:votre_password@localhost:5432/medirdv"
   JWT_SECRET="votre_cle_secrete_jwt_super_longue"
   ```
3. Lancez le serveur local :
   ```bash
   npm run dev
   ```
   *L'API écoutera sur http://localhost:3000*

### 4. Frontend (Application Web)
1. Ouvrez un nouveau terminal et naviguez dans le dossier `app-medical/` :
   ```bash
   cd app-medical
   npm install
   ```
2. Lancez le serveur de développement Angular :
   ```bash
   npm run start
   ```
   *L'interface sera accessible sur http://localhost:4200*

---

## 🔑 Comptes de test

Le script `seed.sql` génère automatiquement les utilisateurs suivants pour vous permettre de tester toutes les fonctionnalités :

| Rôle | Adresse Email | Mot de passe | Accès |
|---|---|---|---|
| **Administrateur** | `admin@medirdv.com` | `Admin@1234` | Tableau de bord complet (Centres, Médecins, Absences, RDV). |
| **Patient 1** | `patient@medirdv.com` | `Patient@1234` | Prise de RDV et historique personnel. |
| **Patient 2** | `patient2@medirdv.com` | `Patient@1234` | Prise de RDV et historique personnel. |

> *Note : Il est possible de naviguer sur l'application de manière anonyme, mais la validation finale d'un rendez-vous requiert une connexion (création de compte ou utilisation d'un compte de test).*
