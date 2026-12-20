# L'enquête de SQL City

Un meurtre a été commis à SQL City le 15 janvier 2018. L'enquête n'a jamais abouti et le
dossier est resté ouvert.

La police locale ne t'envoie pas un rapport. Elle t'envoie le **dump** de sa base de données :
le schéma de ses tables et tout ce qu'elles contiennent, dans un seul fichier. Un dump est ce
qu'on garde quand on sauvegarde une base, et ce qu'on rejoue quand on la remet en service
ailleurs. Celui de SQL City pèse un peu plus d'un mégaoctet et contient dix mille personnes.

N'essaie pas de l'ouvrir dans ton éditeur, il est compressé et illisible. Il ne se lit qu'en
le rejouant dans un serveur, puis en l'interrogeant.

Tout ce que la police sait est dedans. Personne ne t'indiquera quelle table regarder.

## 1. Charger le dossier

Le dump est un fichier. Il ne va pas dans ton dépôt, il ne t'appartient pas : récupère-le dans
ton répertoire personnel.

```bash
cd ~
curl -O https://mmarchand-nsi.github.io/assets/police.dump
```

Crée ensuite une base vide pour l'accueillir :

```bash
psql -h localhost -U postgres -c "CREATE DATABASE police;"
```

Puis rejoue le dump dedans. `pg_restore` est l'outil qui fait cela, et il s'installe avec
PostgreSQL :

```bash
pg_restore -h localhost -U postgres -d police police.dump
```

Il ne dit rien, et c'est bon signe : il ne parle que pour signaler une erreur. Le chargement
prend quelques secondes.

!!! fondamental "Un dump n'est pas une base"
    Le fichier que tu viens de télécharger n'est pas interrogeable. C'est une **copie**, que
    seul un serveur sait relire. La base, elle, est maintenant dans ton PostgreSQL, et elle y
    restera quand tu fermeras tout. Tu peux effacer le fichier, et tu peux aussi le rejouer
    sur une autre machine : c'est précisément ce que la police a fait pour te l'envoyer.

Connecte-toi pour travailler :

```bash
psql -h localhost -U postgres -d police
```

Vérifie tout de suite avec `\dt` : **neuf** tables. Si tu n'en vois aucune, le chargement a
échoué et il faut reprendre au `CREATE DATABASE`.

## 2. Reconnaître le terrain

Avant de chercher qui que ce soit, regarde ce que la police possède.

!!! question "Exercice 1"
    Décris les tables qui te paraissent utiles. Pour chacune, note en une ligne ce qu'une de
    ses lignes représente, et quelle colonne est sa clé primaire. Une des tables n'a pas de
    clé primaire du tout : nomme-la, et dis ce que la police perd en ne lui en ayant pas
    donné.

    ??? tip "Indice léger"
        Une commande de `psql` te donne tout cela table par table.

    ??? tip "Indice plus précis"
        `\d person` décrit une table : ses colonnes, leur type, et les contraintes posées
        dessus. Quand une clé primaire existe, elle apparaît sous `Indexes`, suivie de la
        colonne entre parenthèses.

Huit tables portent des données, la neuvième est vide : `solution` servira à la fin. Et rien
n'empêche aujourd'hui la police d'enregistrer deux fois le même rapport de scène de crime,
puisque aucune colonne n'y est déclarée unique.

!!! question "Exercice 2"
    La table `person` a une colonne `license_id`, qui désigne une ligne de `drivers_license`.
    Compte les personnes, puis compte les lignes que rend la jointure entre `person` et
    `drivers_license`. Les deux nombres ne sont pas égaux. Explique l'écart.

    ??? tip "Indice léger"
        Tu as déjà vu une jointure perdre des lignes, dans le chapitre précédent.

    ??? tip "Indice plus précis"
        Une jointure ne garde que les couples qui s'apparient. Si une personne porte un
        `license_id` auquel aucune ligne de `drivers_license` ne répond, cette personne
        disparaît du résultat.

Le schéma de la police le dit lui-même. Lance `\d person` : sous `Referenced by`, trois
tables déclarent une clé étrangère qui **pointe vers** `person`. Mais `person` n'en déclare
aucune qui **parte** d'elle. Ses colonnes `license_id` et `ssn` désignent des lignes d'autres
tables, et rien ne garantit que ces lignes existent, parce que personne n'a posé la
contrainte. C'est l'autre face de ce que tu as vu à la page précédente : quand la contrainte
est déclarée, le serveur **refuse** une ligne qui renverrait dans le vide. Quand elle ne l'est
pas, la base accepte tout, et des années plus tard il reste cinq personnes sans permis
retrouvable et deux mille quatre cent quatre-vingt-dix-sept sans revenu déclaré.

## 3. Deux outils que tu n'as pas encore vus

Un témoin ne dira jamais « le numéro de membre vaut exactement 48Z55 ». Il dira « ça commençait
par 48Z ». Tu as besoin de comparer autrement qu'avec `=`.

`LIKE` compare à un **motif**, où `%` remplace n'importe quelle suite de caractères :

```sql
SELECT name FROM person WHERE name LIKE 'Annabel%';
```

| motif | ce qu'il accepte |
|---|---|
| `'48Z%'` | commence par `48Z` |
| `'%H42W%'` | contient `H42W` |
| `'%Dr'` | se termine par `Dr` |

`LIMIT` coupe le résultat après un nombre de lignes donné. Avec `ORDER BY`, il donne le premier
ou le dernier :

```sql
SELECT name, address_number FROM person
WHERE address_street_name = 'Northwestern Dr'
ORDER BY address_number DESC
LIMIT 1;
```

## 4. L'enquête

Tu pars d'ici, et c'est le seul endroit où on te donne la requête :

```sql
SELECT * FROM crime_scene_report
WHERE city = 'SQL City' AND date = 20180115;
```

Trois rapports ce jour-là, un seul meurtre. Lis sa description : elle nomme deux témoins et dit
où les trouver.

!!! question "Exercice 3"
    Retrouve les deux témoins dans `person`, puis lis leur témoignage dans `interview`.

    ??? tip "Indice léger"
        La description dit une rue et un numéro pour l'un, une rue et un prénom pour l'autre.

    ??? tip "Indice plus précis"
        `interview.person_id` désigne `person.id`. Une jointure entre les deux tables te rend
        le nom et le témoignage côte à côte.

!!! question "Exercice 4"
    Les deux témoignages donnent ensemble quatre renseignements sur le même homme. Écris une
    requête qui ne rend que lui.

    ??? tip "Indice léger"
        Les quatre renseignements sont dispersés dans trois tables, et aucune des trois ne
        porte le nom de l'homme.

    ??? tip "Indice plus précis"
        Le sac vient de `get_fit_now_member`, le passage à la salle de
        `get_fit_now_check_in`, la plaque de `drivers_license`, et c'est `person` qui relie le
        tout. Deux des quatre conditions ne s'écrivent pas avec `=`.

## 5. Vérifier ta réponse

La police a laissé dans la base le moyen de vérifier une accusation. Insère ton suspect dans la
table `solution`, en gardant le `1` :

```sql
INSERT INTO solution VALUES (1, 'Nom du suspect');
```

Le serveur te répond immédiatement par un message `NOTICE`. Tu peux aussi relire la réponse :

```sql
SELECT value FROM solution;
```

Tu peux te tromper autant de fois que nécessaire : chaque nouvelle accusation remplace la
précédente.

## 6. Le commanditaire

Si ton accusation est juste, le message t'annonce que l'affaire n'est pas close : l'homme que
tu as identifié a été payé. Son propre témoignage décrit la personne qui l'a payé, et c'est
tout ce dont tu disposes.

!!! question "Exercice 5"
    Identifie la commanditaire, et vérifie-la dans `solution`.

    ??? tip "Indice léger"
        Le témoignage donne quatre caractéristiques physiques ou matérielles, et un
        événement auquel elle s'est rendue.

    ??? tip "Indice plus précis"
        Les quatre premières se lisent dans `drivers_license` et laissent trois femmes. La
        cinquième se lit dans `facebook_event_checkin`, et une seule des trois y figure. Tu
        n'as pas besoin de compter ses passages : la jointure te les montre.

## 7. Ce que tu rends

Dans le répertoire `sgbd` de ton dépôt, un fichier `enquete.sql` contenant **toutes** tes
requêtes dans l'ordre où tu les as écrites, chacune précédée d'un commentaire d'une ligne qui
dit ce que tu cherchais :

```sql
-- Les rapports du 15 janvier 2018 à SQL City
SELECT * FROM crime_scene_report
WHERE city = 'SQL City' AND date = 20180115;
```

Les requêtes qui n'ont rien donné restent dans le fichier. Un dossier d'enquête garde les
pistes mortes.

---

*La base de cette enquête est le SQL Murder Mystery de Joon Park et Cathy He
([NUKnightLab](https://github.com/NUKnightLab/sql-mysteries), Knight Lab, Northwestern
University), code sous licence MIT et textes sous licence
[CC BY-SA 4.0](https://creativecommons.org/licenses/by-sa/4.0/). Elle a été portée de SQLite
vers PostgreSQL pour cette page, données inchangées.*
