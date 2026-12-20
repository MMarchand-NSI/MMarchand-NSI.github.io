<!-- Contenu de docs/assets/videos.sql, inclus par les pages du chapitre
     « Bases de donnees » (pymdownx.snippets). UNE SEULE copie, pour qu'une
     correction ne puisse jamais contredire la base reellement chargee. Toute
     modification de videos.sql se repercute ici, et nulle part ailleurs. -->

??? note "Le contenu des trois tables, à rouvrir quand tu en as besoin"
    La base est minuscule exprès : elle tient sous les yeux, ce qui permet de **prévoir** le
    résultat d'une requête avant de la lancer.

    `chaine`

    | id_chaine | nom | abonnes |
    |---|---|---|
    | 1 | Bricologie | 14200 |
    | 2 | Cuisine du dimanche | 8300 |
    | 3 | Nuit du code | 2100 |
    | 4 | Potager urbain | 600 |

    `video`

    | id_video | titre | duree_s | vues | id_chaine |
    |---|---|---|---|---|
    | 10 | Réparer un robinet | 540 | 91000 | 1 |
    | 11 | Poser une étagère | 320 | 12400 | 1 |
    | 12 | Pâte à crêpes | 180 | 55000 | 2 |
    | 13 | Résoudre un labyrinthe | 900 | 3100 | 3 |

    `commentaire`

    | id_commentaire | texte | jour | id_video |
    |---|---|---|---|
    | 100 | Merci, ça a marché du premier coup | 2027-03-02 | 10 |
    | 101 | Quelle clé de 12 faut-il ? | 2027-03-03 | 10 |
    | 102 | Beaucoup trop de sucre | 2027-03-05 | 12 |
