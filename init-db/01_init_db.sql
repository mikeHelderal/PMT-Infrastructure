
-- 1. STRUCTURE DES TABLES

CREATE TABLE IF NOT EXISTS roles (
    id SERIAL PRIMARY KEY,
    libelle VARCHAR(50) UNIQUE NOT NULL
    );

CREATE TABLE IF NOT EXISTS utilisateurs (
    id BIGSERIAL PRIMARY KEY,
    email VARCHAR(255) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    username VARCHAR(100) NOT NULL
    );

CREATE TABLE IF NOT EXISTS projects (
    id SERIAL PRIMARY KEY,
    nom VARCHAR(255) NOT NULL,
    description TEXT NOT NULL,
    date_debut TIMESTAMP,
    admin_id BIGINT NOT NULL REFERENCES utilisateurs(id),
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    );

CREATE TABLE IF NOT EXISTS membres_projet (
    id SERIAL PRIMARY KEY,
    projet_id INTEGER NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    utilisateur_id BIGINT NOT NULL REFERENCES utilisateurs(id),
    role_id INTEGER NOT NULL REFERENCES roles(id),
    date_arrivee DATE NOT NULL DEFAULT CURRENT_DATE
    );

CREATE TABLE IF NOT EXISTS tasks (
    id SERIAL PRIMARY KEY,
    nom VARCHAR(255) NOT NULL,
    status VARCHAR(50),
    description TEXT,
    priorite VARCHAR(50),
    date_echeance DATE,
    date_fin_reelle DATE,
    projet_id INTEGER NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    assignee_id BIGINT REFERENCES utilisateurs(id),
    assigne_a_membre_id INTEGER REFERENCES membres_projet(id)
    );

CREATE TABLE IF NOT EXISTS historique_taches (
    id SERIAL PRIMARY KEY,
    tache_id INTEGER NOT NULL REFERENCES tasks(id) ON DELETE CASCADE,
    auteur_membre_id INTEGER NOT NULL REFERENCES membres_projet(id),
    action VARCHAR(255) NOT NULL,
    date_action TIMESTAMP DEFAULT CURRENT_TIMESTAMP
    );

-- 2. INSERTION DES DONNÉES DE RÉFÉRENCE (ROLES & UTILISATEURS)

INSERT INTO roles (id, libelle) VALUES
    (1, 'ADMIN'),
    (2, 'MEMBER'),
    (3, 'OBSERVATEUR')
    ON CONFLICT (id) DO NOTHING;

INSERT INTO utilisateurs (id, email, password, username) VALUES
    (1, 'admin@pmt.com', 'admin123', 'SuperAdmin'),
    (2, 'dev@pmt.com', 'dev123', 'DeveloppeurJS'),
    (3, 'testeur@pmt.com', 'test123', 'QualityAssurance')
    ON CONFLICT (id) DO NOTHING;

-- 3. INSERTION DES DONNÉES DE TEST

-- Un projet pilote
INSERT INTO projects (id, nom, description, admin_id, date_debut) VALUES
    (1, 'Projet Alpha : Migration Cloud', 'Migration des services vers AWS et Dockerisation', 1, NOW())
    ON CONFLICT (id) DO NOTHING;

-- Assignation des membres avec rôles
INSERT INTO membres_projet (id, projet_id, utilisateur_id, role_id) VALUES
    (1, 1, 1, 1),
    (2, 1, 2, 2),
    (3, 1, 3, 3)
    ON CONFLICT (id) DO NOTHING;

-- Quelques tâches initiales
INSERT INTO tasks (id, nom, status, description, priorite, projet_id, assigne_a_membre_id, assignee_id) VALUES
    (1, 'Configurer Docker Compose', 'EN_COURS', 'Préparer le fichier de déploiement', 'HAUTE', 1, 1, 1),
    (2, 'Tests unitaires API', 'A_FAIRE', 'Couverture de code 60% requise', 'MOYENNE', 1, 2, 2)
    ON CONFLICT (id) DO NOTHING;

-- Historique pour démonstration
INSERT INTO historique_taches (id, tache_id, auteur_membre_id, action) VALUES
    (1, 1, 1, 'Création de la tâche'),
    (2, 1, 1, 'Passage au statut EN_COURS')
    ON CONFLICT (id) DO NOTHING;

-- 4. RÉALIGNEMENT DES SÉQUENCES
SELECT setval('roles_id_seq', (SELECT MAX(id) FROM roles));
SELECT setval('utilisateurs_id_seq', (SELECT MAX(id) FROM utilisateurs));
SELECT setval('projects_id_seq', (SELECT MAX(id) FROM projects));
SELECT setval('membres_projet_id_seq', (SELECT MAX(id) FROM membres_projet));
SELECT setval('tasks_id_seq', (SELECT MAX(id) FROM tasks));
SELECT setval('historique_taches_id_seq', (SELECT MAX(id) FROM historique_taches));