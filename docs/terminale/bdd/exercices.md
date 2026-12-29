# Les exercices

Jusqu'ici tu as travaillé sur trois tables de dix lignes, que tu pouvais vérifier à l'œil.
Cette page te donne deux vraies tables. La première, `world`, porte **195 pays**, une
ligne par pays.

| colonne | ce qu'elle contient |
|---|---|
| `name` | le nom du pays, en anglais |
| `continent` | son continent, en anglais |
| `area` | sa superficie en km² |
| `population` | sa population |
| `gdp` | son produit intérieur brut en dollars |
| `capital` | sa capitale |
| `tld` | son extension internet (`.fr`, `.de`) |

Une seconde table, `nobel`, porte les **907 prix Nobel** décernés de 1901 à 2023, avec trois
colonnes : `yr` l'année, `subject` le domaine (`chemistry`, `literature`, `medicine`, `peace`,
`physics`, en minuscules) et `winner` le lauréat.

Les noms de colonnes, de pays et de domaines sont en anglais : ce sont les tables telles
qu'elles sont publiées par [SQLZoo](https://sqlzoo.net), un site d'entraînement au SQL. Sept
lauréats y portent un `?` à la place d'une lettre, parce que la base d'origine ne sait pas
stocker cette lettre. Ce n'est pas une faute de frappe, et ce n'est pas réparé.

{{sqlide titre="Console SQL:" init="assets/exercices.sql" espace="exercices"}}

<div data-sql-flottant="true"></div>

!!! tip "Commence par regarder"
    ```sql
    SELECT *
    FROM world;
    ```

    Tu obtiens les 195 lignes. Fais défiler le résultat : tu verras que certaines cases sont
    vides. Toutes les données ne sont pas connues pour tous les pays.

!!! warning "Une apostrophe dans une valeur"
    Les guillemets simples délimitent le texte, donc une apostrophe dans le texte doit être
    **doublée**, sinon SQL croit que la valeur s'arrête là.

    ```sql
    SELECT name
    FROM world
    WHERE capital = 'St. John''s';
    ```

    Deux apostrophes collées, pas un guillemet double. La requête ci-dessus rend
    `Antigua and Barbuda`.

## 1. Prendre la table en main

!!! question "Exercice 6"
    1. La population de l'Allemagne (`Germany`).
    2. Le nom et la population de la Suède, de la Norvège et du Danemark (`Sweden`,
       `Norway`, `Denmark`), en une seule requête.
    3. Le nom et la superficie des pays dont la superficie vaut au moins 200000 km² et au
       plus 250000 km².
    4. La capitale de la Côte d'Ivoire (`Côte d'Ivoire`).

??? info "Ce que tu dois obtenir"
    Dans l'ordre : **1, 3, 8 et 1 ligne**.

    La 1 rend **80716000**. La 2 rend `Denmark` 5634437, `Norway` 5124383 et `Sweden`
    9675885. La 3 va de `Belarus` à `United Kingdom`. La 4 rend `Yamoussoukro`.

??? warning "Correction de l'exercice 6"
    ```sql
    SELECT population
    FROM world
    WHERE name = 'Germany';

    SELECT name, population
    FROM world
    WHERE name = 'Sweden' OR name = 'Norway' OR name = 'Denmark';

    SELECT name, area
    FROM world
    WHERE area >= 200000 AND area <= 250000;

    SELECT capital
    FROM world
    WHERE name = 'Côte d''Ivoire';
    ```

    La 2 demande trois conditions reliées par `OR` : une ligne est gardée si elle remplit
    l'une **ou** l'autre.

## 2. Choisir les lignes

!!! question "Exercice 7"
    1. Le nom, le continent et la population de tous les pays.
    2. Le nom des pays dont la population est d'au moins 200 millions.
    3. Le nom et la capitale des pays dont la capitale porte exactement le même nom que le
       pays.
    4. Le nom des pays dont la superficie dépasse 3000000 km² **ou** dont la population
       dépasse 250 millions.
    5. Le nom et la population des pays d'Asie (`Asia`) qui ont plus de 100 millions
       d'habitants.
    6. Le nom et la population des pays d'Océanie (`Oceania`), du plus peuplé au moins
       peuplé.

??? info "Ce que tu dois obtenir"
    Dans l'ordre : **195, 5, 4, 8, 6 et 14 lignes**.

    La 2 rend `Brazil`, `China`, `India`, `Indonesia` et `United States`. La 3 rend
    `Djibouti`, `Luxembourg`, `San Marino` et `Singapore`. La 5 ajoute `Bangladesh`, `Japan`
    et `Pakistan` aux trois pays d'Asie de la 2. La 6 commence par `Australia` et finit par
    `Nauru`.

??? warning "Correction de l'exercice 7"
    ```sql
    SELECT name, continent, population
    FROM world;

    SELECT name
    FROM world
    WHERE population >= 200000000;

    SELECT name, capital
    FROM world
    WHERE name = capital;

    SELECT name
    FROM world
    WHERE area >= 3000000 OR population >= 250000000;

    SELECT name, population
    FROM world
    WHERE continent = 'Asia' AND population > 100000000;

    SELECT name, population
    FROM world
    WHERE continent = 'Oceania'
    ORDER BY population DESC;
    ```

    La 4 rend trois pays de plus que la 2 : le `OR` ajoute l'Australie, le Canada et la
    Russie, qui sont vastes sans être très peuplés.

    La 3 compare **deux colonnes** au lieu de comparer une colonne à un texte.

## 3. Les prix Nobel

Tu changes de table. Tout ce que tu viens de faire sur `world` se refait sur `nobel`, qui a
trois colonnes et 907 lignes.

!!! question "Exercice 8"
    1. L'année, le domaine et le lauréat des prix de 1950.
    2. Le lauréat du prix de littérature de 1962.
    3. L'année et le domaine des prix reçus par Albert Einstein.
    4. Les lauréats du prix de la paix depuis 2000 (année 2000 comprise).
    5. L'année, le domaine et le lauréat des prix de littérature des années 1980, c'est-à-dire
       de 1980 à 1989.
    6. L'année, le domaine et le lauréat des prix de chimie de 1984 **et** des prix de physique
       de 1980.
    7. L'année, le domaine et le lauréat des prix de 1980 qui ne sont ni en chimie ni en
       médecine.
    8. L'année et le domaine du prix reçu par Eugene O'Neill.

??? info "Ce que tu dois obtenir"
    Dans l'ordre : **8, 1, 1, 35, 10, 3, 4 et 1 ligne**.

    La 2 rend `John Steinbeck`. La 3 rend 1921 et `physics`. La 8 rend 1936 et `literature`.

??? warning "Correction de l'exercice 8"
    ```sql
    SELECT yr, subject, winner
    FROM nobel
    WHERE yr = 1950;

    SELECT winner
    FROM nobel
    WHERE yr = 1962 AND subject = 'literature';

    SELECT yr, subject
    FROM nobel
    WHERE winner = 'Albert Einstein';

    SELECT winner
    FROM nobel
    WHERE subject = 'peace' AND yr >= 2000;

    SELECT yr, subject, winner
    FROM nobel
    WHERE subject = 'literature' AND yr >= 1980 AND yr <= 1989;

    SELECT yr, subject, winner
    FROM nobel
    WHERE (subject = 'chemistry' AND yr = 1984) OR (subject = 'physics' AND yr = 1980);

    SELECT yr, subject, winner
    FROM nobel
    WHERE yr = 1980 AND subject <> 'chemistry' AND subject <> 'medicine';

    SELECT yr, subject
    FROM nobel
    WHERE winner = 'Eugene O''Neill';
    ```

    Les parenthèses de la 6 ne changent pas le résultat, `AND` étant déjà évalué avant `OR`.
    Elles sont là pour que le regroupement se voie.

## 4. Compter et additionner

Tu ne peux plus vérifier à l'œil : la table a 195 lignes. C'est la machine qui compte.

!!! question "Exercice 9"
    1. La population totale du monde.
    2. La liste des continents, chacun une seule fois.
    3. Le produit intérieur brut total de l'Afrique (`Africa`).
    4. Le nombre de pays dont la superficie dépasse 1000000 km².
    5. La superficie du plus grand pays.
    6. La population moyenne des pays d'Europe (`Europe`).

??? info "Ce que tu dois obtenir"
    Chacune rend **une seule ligne**, sauf la 2 qui en rend **8**.

    Dans l'ordre : **7094523310** habitants, les 8 continents, **1776575000000** dollars,
    **28** pays, **17125242** km², et une moyenne que la console écrit `13869587.5`.

??? warning "Correction de l'exercice 9"
    ```sql
    SELECT SUM(population)
    FROM world;

    SELECT DISTINCT continent
    FROM world;

    SELECT SUM(gdp)
    FROM world
    WHERE continent = 'Africa';

    SELECT COUNT(*)
    FROM world
    WHERE area > 1000000;

    SELECT MAX(area)
    FROM world;

    SELECT AVG(population)
    FROM world
    WHERE continent = 'Europe';
    ```

    Les 17125242 km² de la 5 sont ceux de la Russie.

    La 6 rend un nombre à virgule : une moyenne n'a aucune raison de tomber juste.

!!! info "La suite"
    Tu viens de voir que `video` porte une colonne `id_chaine`, et que `commentaire` porte
    une colonne `id_video`. Ces colonnes ne servent à rien tant qu'on interroge **une seule
    table**. Page suivante : [la jointure](jointure.md), qui s'en sert pour interroger deux
    tables à la fois.
