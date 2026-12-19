# Le modèle relationnel

Depuis le début de l'année, quand tu veux une information, tu vas la chercher toi-même :
tu parcours un tableau, tu descends dans un dictionnaire, tu écris la boucle.

Ici, tu ne parcours plus rien. Tu **décris ce que tu veux**, et un autre programme va le
chercher. Ce programme s'appelle un **système de gestion de bases de données**, en abrégé
un SGBD, et le langage dans lequel tu lui parles s'appelle **SQL**.

## 1. La base avec laquelle on travaille

Elle décrit des chaînes de vidéos, leurs vidéos et les commentaires reçus. Elle est
volontairement minuscule : tu peux la garder en tête, donc tu pourras **prédire** le
résultat d'une requête avant de la lancer.

**Table `chaine`**

| id_chaine | nom | abonnes |
|---|---|---|
| 1 | Bricologie | 14200 |
| 2 | Cuisine du dimanche | 8300 |
| 3 | Nuit du code | 2100 |

**Table `video`**

| id_video | titre | duree_s | vues | id_chaine |
|---|---|---|---|---|
| 10 | Réparer un robinet | 540 | 91000 | 1 |
| 11 | Poser une étagère | 320 | 12400 | 1 |
| 12 | Pâte à crêpes | 180 | 55000 | 2 |
| 13 | Résoudre un labyrinthe | 900 | 3100 | 3 |

**Table `commentaire`**

| id_commentaire | texte | jour | id_video |
|---|---|---|---|
| 100 | Merci, ça a marché du premier coup | 2027-03-02 | 10 |
| 101 | Quelle clé de 12 faut-il ? | 2027-03-03 | 10 |
| 102 | Beaucoup trop de sucre | 2027-03-05 | 12 |

## 2. Le vocabulaire, et il est court

Le programme fixe six mots, pas un de plus.

| mot | ce qu'il désigne | sur notre base |
|---|---|---|
| **relation** | une table | `chaine`, `video`, `commentaire` |
| **attribut** | une colonne, avec son nom | `titre`, `vues`, `abonnes` |
| **domaine** | l'ensemble des valeurs qu'un attribut peut prendre | `vues` est un entier, `titre` est du texte |
| **clé primaire** | l'attribut qui identifie une ligne et une seule | `id_video` dans `video` |
| **clé étrangère** | un attribut qui désigne la clé primaire d'une autre relation | `id_chaine` dans `video` |
| **schéma relationnel** | la description de toutes les relations et de leurs clés | le bloc du 4. ci-dessous |

Une ligne d'une table s'appelle aussi un **enregistrement**, et les sujets de bac emploient
les deux mots.

!!! question "Exercice 1"
    Réponds sur ton cahier, sans rien exécuter.

    - Combien la relation `video` a-t-elle d'attributs ?
    - Combien la relation `video` contient-elle de lignes ?
    - Quel est le domaine de l'attribut `duree_s` ?
    - Quel est le domaine de l'attribut `jour` dans `commentaire` ?

??? warning "Correction de l'exercice 1"
    - **5 attributs** : `id_video`, `titre`, `duree_s`, `vues`, `id_chaine`.
    - **4 lignes**.
    - `duree_s` contient des **entiers** (une durée en secondes).
    - `jour` contient du **texte**, écrit dans le format `AAAA-MM-JJ`. SQLite n'a pas de
      type date, c'est donc bien du texte, même si cela ressemble à une date.

## 3. La structure n'est pas le contenu

C'est la première chose que le programme demande de savoir distinguer, et une question qui
revient régulièrement dans les sujets.

- La **structure**, c'est la liste des relations, de leurs attributs et de leurs domaines.
  Elle ne change presque jamais.
- Le **contenu**, c'est l'ensemble des lignes présentes à un instant donné. Il change à
  chaque nouvelle vidéo.

Ajouter une vidéo change le contenu. Ajouter un attribut `miniature` à `video` change la
structure.

!!! question "Exercice 2"
    Pour chacune de ces six questions, dis si elle porte sur la **structure** ou sur le
    **contenu**.

    1. Combien y a-t-il de chaînes ?
    2. Combien la table `chaine` a-t-elle de colonnes ?
    3. Quel est le titre de la vidéo 12 ?
    4. Peut-on stocker la date de publication d'une vidéo ?
    5. Quelle chaîne a le plus d'abonnés ?
    6. Un commentaire peut-il exister sans vidéo ?

??? warning "Correction de l'exercice 2"
    1. Contenu. 2. Structure. 3. Contenu. 4. Structure. 5. Contenu. 6. Structure.

    La 6 est la plus intéressante : « un commentaire peut-il exister sans vidéo » ne se lit
    pas dans les lignes, elle se lit dans la **clé étrangère**, donc dans la structure.

## 4. Le schéma relationnel

C'est l'écriture que les sujets de bac emploient. La **clé primaire est soulignée**, et une
**clé étrangère est précédée d'un `#`**.

<pre>
chaine(<u>id_chaine</u>, nom, abonnes)
video(<u>id_video</u>, titre, duree_s, vues, #id_chaine)
commentaire(<u>id_commentaire</u>, texte, jour, #id_video)
</pre>

Ce bloc de trois lignes dit tout ce que les trois tables du 1. disaient, sans une seule
donnée. C'est exactement la distinction du 3.

### Ce que promet une clé primaire

Deux lignes de `chaine` ne peuvent pas avoir le même `id_chaine`. Le SGBD **refusera** une
insertion qui le tenterait. Tu verras ce refus à l'oeuvre dans la page suivante.

Pourquoi ne pas prendre `nom` comme clé primaire ? Parce que rien n'interdit à deux chaînes
de porter le même nom. Une clé primaire doit identifier une ligne **à coup sûr**, pas la
plupart du temps.

### Ce que promet une clé étrangère

`video.id_chaine` ne peut contenir qu'une valeur qui existe déjà dans `chaine.id_chaine`.
Autrement dit : **une vidéo ne peut pas appartenir à une chaîne qui n'existe pas**. Là
encore, le SGBD refuse.

!!! question "Exercice 3"
    Sur ton cahier.

    1. Dans le schéma ci-dessus, quelles sont les deux clés étrangères, et vers quelle
       relation pointe chacune ?
    2. On veut ajouter les abonnements : un abonné peut suivre plusieurs chaînes. On crée
       une relation `abonne(id_abonne, pseudo, courriel)`. Écris son schéma relationnel en
       soulignant sa clé primaire.
    3. Pourquoi `pseudo` serait-il un mauvais choix de clé primaire pour `abonne` ?

??? warning "Correction de l'exercice 3"
    1. `video.id_chaine` pointe vers `chaine.id_chaine`, et `commentaire.id_video` pointe
       vers `video.id_video`.
    2. `abonne(id_abonne, pseudo, courriel)`, avec `id_abonne` souligné. Aucune clé
       étrangère : la relation ne désigne encore personne.
    3. Pour la même raison que `nom` dans `chaine` : deux abonnés pourraient choisir le même
       pseudo, et surtout un abonné peut vouloir en changer. Une clé primaire qui change
       oblige à corriger partout où elle est désignée.

## 5. Les services que rend un SGBD

Tu aurais pu ranger tout cela dans un fichier texte et écrire les recherches en Python. Le
programme demande de savoir **identifier** ce qu'un SGBD te donne en plus. Il y en a quatre.

| service | ce qu'il règle |
|---|---|
| **persistance** | les données survivent à l'arrêt du programme et de la machine |
| **accès concurrents** | plusieurs personnes écrivent en même temps sans s'écraser |
| **efficacité des requêtes** | le SGBD choisit lui-même comment chercher vite dans beaucoup de lignes |
| **sécurisation des accès** | chacun ne voit et ne modifie que ce à quoi il a droit |

!!! question "Exercice 4"
    Associe chaque situation au service concerné.

    1. Deux personnes commentent la même vidéo à la même seconde, et les deux commentaires
       sont enregistrés.
    2. On retrouve ses vidéos après avoir éteint le serveur.
    3. Une recherche parmi deux millions de commentaires répond en un dixième de seconde.
    4. Un spectateur ne peut pas modifier le nombre d'abonnés d'une chaîne.

??? warning "Correction de l'exercice 4"
    1. Accès concurrents. 2. Persistance. 3. Efficacité des requêtes. 4. Sécurisation des accès.

!!! info "La suite"
    Page suivante : [alimenter la base](alimentation.md), c'est-à-dire ajouter, modifier et
    supprimer des lignes. C'est là que les deux promesses du 4. se montrent, en refusant.
