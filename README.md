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

🔗 **Application déployée (Frontend) :** [https://medical-frontend-psi.vercel.app](https://medical-frontend-psi.vercel.app)
🔗 **API Backend :** [https://medical-backend-zz1b.onrender.com](https://medical-backend-zz1b.onrender.com)
🔗 **Dépôt Frontend :** [https://github.com/augustinkolie/medical-frontend](https://github.com/augustinkolie/medical-frontend)
🔗 **Dépôt Backend :** [https://github.com/augustinkolie/medical-backend](https://github.com/augustinkolie/medical-backend)

---

## ✨ Fonctionnalités

### 🩺 Prise de rendez-vous (Parcours Patient)
1. **Choix du centre médical** : L'utilisateur peut parcourir et sélectionner un centre de santé.
2. **Sélection de la spécialité** : Affichage dynamique des spécialités disponibles dans le centre choisi.
3. **Choix du médecin** : Filtrage automatique des médecins selon la spécialité et le centre sélectionnés.
4. **Réservation** : Sélection d'un créneau horaire. Les créneaux déjà réservés et les absences du médecin sont automatiquement bloqués et exclus.

### 🏥 Gestion des entités (Espace Administration)
- **Centres médicaux** : Création, lecture, modification et suppression (CRUD).
- **Spécialités médicales** : Gestion des spécialités rattachées aux médecins.
- **Médecins** : Ajout et gestion du personnel médical (nom, prénom, email, spécialité, centre d'affectation).
- **Absences** : Déclaration des absences (maladie, congés, autre).
- **Rendez-vous** : Tableau de bord de suivi avec possibilité de confirmer ou d'annuler les rendez-vous pris par les patients.

---

## 🛠 Choix techniques

| Couche | Technologie choisie | Justification |
|---|---|---|
| **Frontend** | **Angular 17** | Standalone Components, Signals, zoneless — application réactive et moderne. |
| **Backend** | **Node.js + Express.js** | API REST robuste, asynchrone et maintenable. |
| **Base de données** | **PostgreSQL** | SGBD relationnel idéal pour les contraintes du domaine médical. |
| **ORM** | **Prisma** | Typage strict avec TypeScript, sécurité des requêtes SQL. |
| **Sécurité** | **JWT (JSON Web Token)** | Authentification robuste, distinction Patient / Administration. |
| **Déploiement** | **Vercel + Render** | Frontend sur Vercel, Backend + PostgreSQL sur Render. |

---

## 📁 Architecture et structure

```text
App-Medical/
├── app-medical/       # FRONTEND : Application Angular 17
├── backend/           # BACKEND  : API REST Node.js / Express / Prisma
└── README.md
```

---

## 🚀 Guide d'installation et d'exécution locale

### 1. Prérequis
- **Node.js** (v18+) et **npm**
- **Angular CLI** (v17+) : `npm install -g @angular/cli`
- **Docker Desktop** (pour PostgreSQL)

### 2. Base de données (via Docker)
```bash
docker run --name medirdv_postgres \
  -e POSTGRES_USER=medirdv_user \
  -e POSTGRES_PASSWORD=medirdv_pass \
  -e POSTGRES_DB=medirdv \
  -p 5432:5432 -d postgres:16
```

### 3. Backend (API)
```bash
cd backend
npm install
npx prisma db push          # Crée les tables
npx ts-node src/seed.ts     # Injecte les données de test
npm run dev                 # Lance le serveur sur http://localhost:3000
```

**Fichier `.env` :**
```env
PORT=3000
NODE_ENV=development
DATABASE_URL="postgresql://medirdv_user:medirdv_pass@localhost:5432/medirdv"
JWT_SECRET="votre_cle_secrete_minimum_32_caracteres"
JWT_EXPIRES_IN="24h"
ALLOWED_ORIGIN="http://localhost:4200"
RATE_LIMIT_WINDOW_MS=900000
RATE_LIMIT_MAX=100
BCRYPT_SALT_ROUNDS=12
```

### 4. Frontend
```bash
cd app-medical
npm install
npm run start               # Lance l'interface sur http://localhost:4200
```

---

## 🔑 Comptes de test

> Sur la page de connexion, cliquez sur les boutons **"Admin"** ou **"Patient"** pour remplir les champs automatiquement.

| Rôle | Adresse Email | Mot de passe | Accès |
|---|---|---|---|
| **Administrateur** | `admin@medirdv.com` | `admin123` | Tableau de bord complet (Centres, Médecins, Absences, RDV). |
| **Patient** | `patient@medirdv.com` | `patient123` | Prise de RDV et historique personnel. |

> ⚠️ *Sur la version gratuite de Render, le backend peut mettre 30 à 60 secondes à se réveiller lors du premier accès de la journée.*
