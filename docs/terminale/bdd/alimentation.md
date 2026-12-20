# Alimenter la base

Tu sais lire la base. Tu vas maintenant la remplir et la modifier. Trois ordres suffisent, et
le bac en demande au moins un dans presque tous ses exercices.

| ordre | ce qu'il fait |
|---|---|
| `INSERT INTO` | ajoute une ligne |
| `UPDATE` | modifie des lignes qui existent déjà |
| `DELETE FROM` | supprime des lignes |

!!! info "La console de cette page"
    Elle repart de la base intacte. Tu peux tout casser sans risque : recharger la page la
    remet à neuf.

{{sqlide titre="Console SQL:" init="assets/videos.sql" espace="videos"}}

<div data-sql-flottant="true"></div>

--8<-- "bdd-donnees.md"

## 1. Ajouter une ligne

```sql
INSERT INTO chaine (id_chaine, nom, abonnes)
VALUES (4, 'Atelier vidéo', 0);
```

On nomme la table, puis les colonnes entre parenthèses, puis les valeurs dans le **même
ordre**. Le texte entre apostrophes simples, les nombres sans.

!!! question "Exercice 1"
    Lance la requête ci-dessus, puis `SELECT * FROM chaine;` pour vérifier que la ligne est
    là. Combien la table compte-t-elle de lignes ?

    Ajoute ensuite une vidéo de ton choix publiée par cette nouvelle chaîne, avec le numéro
    20.

??? warning "Correction de l'exercice 1"
    La table `chaine` compte **4** lignes.

    ```sql
    INSERT INTO video (id_video, titre, duree_s, vues, id_chaine)
    VALUES (20, 'Premier montage', 250, 0, 4);
    ```

    Le dernier nombre est **4** : il dit que la vidéo appartient à la chaîne 4.

Les sujets de bac écrivent aussi la forme courte, sans la liste des colonnes :

```sql
INSERT INTO chaine
VALUES (9, 'Atelier son', 0);
```

Elle marche, mais elle oblige à donner **toutes** les valeurs, dans l'ordre exact de la
table. Préfère la première forme, qui dit ce qu'elle fait.

## 2. Trois refus

La base ne se laisse pas écrire n'importe comment. Pour chacun des trois cas qui suivent,
**écris d'abord sur ton cahier** ce que tu crois qu'il va se passer, et pourquoi. Puis lance.

### Refus 1

!!! question "Exercice 2"
    Cette requête passe-t-elle ?

    **Ne lance pas la requête tant que tu n'as pas écrit ta réponse.**

    ```sql
    INSERT INTO chaine (id_chaine, nom, abonnes)
    VALUES (2, 'Autre chaine', 10);
    ```

??? warning "Correction de l'exercice 2"
    Elle échoue :

    ```
    UNIQUE constraint failed: chaine.id_chaine
    ```

    La chaîne 2 existe déjà. Le numéro `id_chaine` sert à **désigner une chaîne et une
    seule**, donc deux lignes ne peuvent pas porter le 2.

### Refus 2, le plus instructif

Une nouvelle chaîne publie sa première vidéo. Quelqu'un écrit les deux requêtes dans cet
ordre.

!!! question "Exercice 3"
    Laquelle des deux échoue, et pourquoi ?

    **Ne lance pas la requête tant que tu n'as pas écrit ta réponse.**

    ```sql
    INSERT INTO video (id_video, titre, duree_s, vues, id_chaine)
    VALUES (14, 'Premier montage', 250, 0, 5);

    INSERT INTO chaine (id_chaine, nom, abonnes)
    VALUES (5, 'Studio du soir', 0);
    ```

    Puis recommence en les lançant **dans l'autre ordre**, avec les numéros 15 et 6. Que se
    passe-t-il ?

??? warning "Correction de l'exercice 3"
    Dans cet ordre, la **première** échoue :

    ```
    FOREIGN KEY constraint failed
    ```

    La vidéo 14 dit appartenir à la chaîne 5, qui n'existe pas encore. La seconde requête,
    elle, passe sans problème.

    Dans l'autre ordre, **les deux passent**. Rien n'a changé que l'ordre, et c'est tout le
    propos : une base refuse de désigner ce qui n'existe pas.

### Refus 3

!!! question "Exercice 4"
    Que fait cette requête ?

    **Ne lance pas la requête tant que tu n'as pas écrit ta réponse.**

    ```sql
    DELETE FROM chaine
    WHERE id_chaine = 1;
    ```

??? warning "Correction de l'exercice 4"
    Elle échoue :

    ```
    FOREIGN KEY constraint failed
    ```

    La chaîne 1 a deux vidéos, les numéros 10 et 11. Les supprimer de `chaine` laisserait ces
    deux vidéos rattachées à une chaîne absente, donc la base refuse.

    **Ce refus n'est pas un bogue.** C'est exactement ce qu'on lui a demandé de garantir. La
    réparation est au 5.

## 3. Modifier des lignes

```sql
UPDATE video
SET vues = 91500
WHERE id_video = 10;
```

Trois morceaux, et chacun compte.

- `UPDATE video` : la table touchée.
- `SET vues = 91500` : la colonne et sa nouvelle valeur.
- `WHERE id_video = 10` : **quelles lignes** sont touchées.

!!! warning "Le `WHERE` n'est pas facultatif"
    `UPDATE video SET vues = 0;` modifie **toutes** les lignes de la table, sans prévenir et
    sans possibilité de revenir en arrière. Le `WHERE` est ce qui choisit les lignes. Prends
    l'habitude de l'écrire avant même le `SET`.

On peut modifier plusieurs colonnes en une fois, séparées par des virgules :

```sql
UPDATE video
SET titre = 'Réparer un robinet qui fuit', duree_s = 560
WHERE id_video = 10;
```

!!! question "Exercice 5"
    Dans cet ordre.

    1. La chaîne `Nuit du code` vient de gagner 400 abonnés. Mets son nombre d'abonnés à jour
       sans écrire 2500 à la main : utilise `abonnes = abonnes + 400`.
    2. La vidéo 13 a été renommée en `Sortir du labyrinthe`. Applique le changement.
    3. Toutes les vidéos de moins de 200 secondes passent à 0 vue. Écris la requête, puis dis
       combien de lignes elle touche.

??? warning "Correction de l'exercice 5"
    ```sql
    UPDATE chaine
    SET abonnes = abonnes + 400
    WHERE nom = 'Nuit du code';

    UPDATE video
    SET titre = 'Sortir du labyrinthe'
    WHERE id_video = 13;

    UPDATE video
    SET vues = 0
    WHERE duree_s < 200;
    ```

    La troisième touche **une seule** ligne, la vidéo 12 qui dure 180 secondes.

    Sur la première : `abonnes = abonnes + 400` se lit « la nouvelle valeur est l'ancienne
    plus 400 ». C'est la même idée que `a = a + 1` en Python.

## 4. Supprimer des lignes

```sql
DELETE FROM commentaire
WHERE id_commentaire = 102;
```

Même remarque que pour `UPDATE`, en pire : `DELETE FROM commentaire;` vide la table entière.

!!! question "Exercice 6"
    Écris la requête qui supprime tous les commentaires de la vidéo 10. Combien de lignes
    sont supprimées ?

??? warning "Correction de l'exercice 6"
    ```sql
    DELETE FROM commentaire
    WHERE id_video = 10;
    ```

    **Deux** lignes, les commentaires 100 et 101.

## 5. Supprimer dans le bon ordre

Reprends le refus 3 : on veut vraiment supprimer la chaîne 1, avec tout ce qui en dépend.

Puisqu'une ligne ne peut pas être supprimée tant que quelque chose la désigne, il faut
commencer par ce qui désigne et finir par ce qui est désigné.

```sql
DELETE FROM commentaire
WHERE id_video = 10;

DELETE FROM commentaire
WHERE id_video = 11;

DELETE FROM video
WHERE id_chaine = 1;

DELETE FROM chaine
WHERE id_chaine = 1;
```

Les commentaires des vidéos de la chaîne, puis les vidéos de la chaîne, puis la chaîne. Les
décomptes sont 2, 0, 2 et 1 ligne.

!!! question "Exercice 7"
    Recharge la page pour repartir d'une base intacte, puis réponds sur ton cahier avant de
    toucher à la console.

    1. On veut supprimer la chaîne 2. Écris la suite complète de requêtes, dans l'ordre.
    2. Combien de lignes chacune supprime-t-elle ?
    3. Que se passerait-il si on lançait ta dernière requête en premier ?

??? warning "Correction de l'exercice 7"
    ```sql
    DELETE FROM commentaire
    WHERE id_video = 12;

    DELETE FROM video
    WHERE id_chaine = 2;

    DELETE FROM chaine
    WHERE id_chaine = 2;
    ```

    1 ligne, puis 1 ligne, puis 1 ligne. La chaîne 2 n'a qu'une vidéo, la 12, qui porte un
    seul commentaire, le 102.

    Lancée en premier, la dernière échouerait sur `FOREIGN KEY constraint failed` : la vidéo
    12 désigne encore la chaîne 2.

!!! info "La suite"
    Tu sais maintenant lire, joindre et modifier. La page suivante met des **mots** sur tout
    ce que tu as manipulé, parce que le bac les emploie :
    [le modèle relationnel](modele.md).
