-- Base d'appui du chapitre « Bases de données » de terminale.
-- Trois relations, deux clés étrangères, une instance minuscule : elle tient
-- à l'oeil, ce qui permet de prédire le résultat d'une requête avant de
-- l'exécuter.
--
-- La chaîne 4 n'a DÉLIBÉRÉMENT aucune vidéo, et les vidéos 11 et 13 aucun
-- commentaire : sans cela, aucune jointure de ce chapitre ne perdrait de
-- ligne, et les élèves croiraient qu'une jointure conserve tout.

PRAGMA foreign_keys = ON;

CREATE TABLE chaine (
    id_chaine INTEGER PRIMARY KEY,
    nom       TEXT    NOT NULL,
    abonnes   INTEGER NOT NULL
);

CREATE TABLE video (
    id_video  INTEGER PRIMARY KEY,
    titre     TEXT    NOT NULL,
    duree_s   INTEGER NOT NULL,
    vues      INTEGER NOT NULL,
    id_chaine INTEGER NOT NULL,
    FOREIGN KEY (id_chaine) REFERENCES chaine(id_chaine)
);

CREATE TABLE commentaire (
    id_commentaire INTEGER PRIMARY KEY,
    texte          TEXT    NOT NULL,
    jour           TEXT    NOT NULL,
    id_video       INTEGER NOT NULL,
    FOREIGN KEY (id_video) REFERENCES video(id_video)
);

INSERT INTO chaine (id_chaine, nom, abonnes) VALUES
    (1, 'Bricologie',          14200),
    (2, 'Cuisine du dimanche',  8300),
    (3, 'Nuit du code',         2100),
    (4, 'Potager urbain',        600);

INSERT INTO video (id_video, titre, duree_s, vues, id_chaine) VALUES
    (10, 'Réparer un robinet',     540, 91000, 1),
    (11, 'Poser une étagère',      320, 12400, 1),
    (12, 'Pâte à crêpes',          180, 55000, 2),
    (13, 'Résoudre un labyrinthe', 900,  3100, 3);

INSERT INTO commentaire (id_commentaire, texte, jour, id_video) VALUES
    (100, 'Merci, ça a marché du premier coup', '2027-03-02', 10),
    (101, 'Quelle clé de 12 faut-il ?',         '2027-03-03', 10),
    (102, 'Beaucoup trop de sucre',             '2027-03-05', 12);
