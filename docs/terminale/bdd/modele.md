# Le modèle relationnel

Tu as lu, joint et modifié une base pendant trois pages. Cette page ne t'apprend pas une
technique de plus : elle met les **mots** du bac sur ce que tu as déjà fait. Chaque mot
renvoie à quelque chose que tu as manipulé.

## 1. Six mots, et ils suffisent

| mot | ce qu'il désigne | dans notre base |
|---|---|---|
| **relation** | une table | `chaine`, `video`, `commentaire` |
| **attribut** | une colonne | `nom`, `duree_s`, `id_chaine` |
| **domaine** | l'ensemble des valeurs qu'un attribut peut prendre | `duree_s` est un entier, `titre` du texte |
| **clé primaire** | l'attribut qui désigne une ligne et une seule | `id_chaine` dans `chaine` |
| **clé étrangère** | l'attribut qui renvoie à la clé primaire d'une autre table | `id_chaine` dans `video` |
| **schéma relationnel** | la liste des tables avec leurs attributs et leurs clés | ci-dessous |

Deux d'entre eux ne sont pas nouveaux : tu t'es servi de la **clé primaire** et de la **clé
étrangère** dès la page sur la [jointure](jointure.md), puisque ce sont elles qui disent
quels couples garder. Les quatre autres nomment des choses que tu manipules depuis la
première page.

!!! warning "Ce sont les six mots du programme, et il n'y en a pas d'autres"
    Tu peux croiser ailleurs les mots *surclé*, *clé candidate*, *n-uplet*, *instance* ou
    *algèbre relationnelle*. Ils ne sont **pas au programme** et ne sont jamais demandés au
    bac. Les six du tableau, eux, le sont.

## 2. Lire un schéma

Le bac écrit un schéma comme ceci. La clé primaire est **soulignée**, la clé étrangère
précédée d'un `#`.

<pre>
chaine(<u>id_chaine</u>, nom, abonnes)
video(<u>id_video</u>, titre, duree_s, vues, #id_chaine)
commentaire(<u>id_commentaire</u>, texte, jour, #id_video)
</pre>

C'est exactement la base que tu manipules depuis la première page. Lis la deuxième ligne :
une vidéo porte un numéro qui la désigne, quatre informations, et un numéro de chaîne qui
renvoie à la table `chaine`. C'est ce numéro partagé qui t'a permis d'écrire la jointure.

!!! question "Exercice 1"
    Sur ton cahier, à partir du schéma seul, sans console.

    1. Combien d'attributs la relation `commentaire` compte-t-elle ?
    2. Quel est le domaine de `jour` ? Et celui de `vues` ?
    3. Quelle relation a deux clés, et lesquelles ?
    4. Pourquoi `commentaire` n'a-t-elle **pas** de clé étrangère vers `chaine`, alors qu'un
       commentaire est bien posé sur une vidéo d'une chaîne ?

??? success "Correction de l'exercice 1"
    1. **Quatre** : `id_commentaire`, `texte`, `jour`, `id_video`.
    2. `jour` est du texte, de la forme `'2027-03-02'`. `vues` est un entier.
    3. `video` et `commentaire` en ont deux chacune : une clé primaire, et une clé étrangère.
       `chaine` n'a qu'une clé primaire.
    4. Parce que l'information est déjà là, **en deux étapes** : le commentaire renvoie à sa
       vidéo, qui renvoie à sa chaîne. La répéter serait une redondance, et c'est exactement
       ce que la section 4 appelle une anomalie.

## 3. Structure et contenu

Deux choses à ne jamais confondre, et le bac pose la question.

- La **structure** est le schéma : les tables, leurs attributs, leurs domaines, leurs clés.
  Elle change rarement, et la changer est une décision.
- Le **contenu** est l'ensemble des lignes. Il change en permanence, à chaque `INSERT`,
  `UPDATE` ou `DELETE`.

Tes `INSERT` et tes `DELETE` de la page précédente ont modifié le **contenu**. Aucun n'a
touché à la **structure** : les trois tables et leurs colonnes sont restées identiques.

!!! question "Exercice 2"
    Pour chacune de ces opérations, dis si elle touche la structure ou le contenu.

    1. Ajouter une chaîne.
    2. Ajouter à `video` une colonne `langue`.
    3. Mettre toutes les vues à 0.
    4. Décider que `titre` ne pourra plus dépasser 80 caractères.
    5. Supprimer la table `commentaire`.

??? success "Correction de l'exercice 2"
    Contenu : 1 et 3. Structure : 2, 4 et 5.

    Le test qui tranche : si l'opération change ce que le **schéma** dit, c'est la structure.

## 4. Les trois anomalies

Le programme demande de **repérer des anomalies dans un schéma**. Il en nomme trois, et
toutes viennent de la même cause : une information écrite à plusieurs endroits.

Imagine qu'au lieu de deux tables, on ait tout mis dans une seule.

| titre | duree_s | nom_chaine | abonnes_chaine |
|---|---|---|---|
| Réparer un robinet | 540 | Bricologie | 14200 |
| Poser une étagère | 320 | Bricologie | 14200 |
| Pâte à crêpes | 180 | Cuisine du dimanche | 8300 |

Le nombre d'abonnés de `Bricologie` est écrit **deux fois**. C'est une **redondance**, et
elle produit trois ennuis.

| anomalie | ce qui se passe |
|---|---|
| **d'insertion** | on ne peut pas enregistrer une chaîne qui n'a encore aucune vidéo : il n'y a pas de ligne où l'écrire |
| **de suppression** | supprimer la dernière vidéo d'une chaîne fait disparaître la chaîne elle-même |
| **de mise à jour** | `Bricologie` gagne des abonnés : il faut modifier deux lignes, et si on en oublie une, la base se contredit |

Le découpage en trois tables supprime les trois d'un coup : le nombre d'abonnés n'est écrit
qu'**une fois**, dans `chaine`.

!!! question "Exercice 3"
    Un établissement range ses élèves dans une seule table :

    ```
    inscription(nom_eleve, classe, nom_prof_principal, salle_de_classe)
    ```

    1. Quelle information est répétée, et combien de fois pour une classe de 30 élèves ?
    2. Donne un exemple d'anomalie de mise à jour.
    3. Donne un exemple d'anomalie d'insertion.
    4. Propose un découpage en deux tables qui règle le problème. Écris-le avec la notation
       du 2.

??? success "Correction de l'exercice 3"
    1. Le professeur principal et la salle sont répétés **30 fois**, une fois par élève.
    2. La classe change de salle : il faut modifier 30 lignes. En en oubliant une, la base
       annonce deux salles pour la même classe.
    3. Une classe créée dont aucun élève n'est encore inscrit ne peut pas être enregistrée.
    4. Par exemple :

       ```
       classe(nom_classe, nom_prof_principal, salle_de_classe)
       eleve(id_eleve, nom_eleve, #nom_classe)
       ```

       Les clés primaires sont `nom_classe` et `id_eleve` : dans un sujet de bac, elles
       seraient soulignées. Chaque information n'est plus écrite qu'une fois. Un découpage
       légèrement différent peut être accepté s'il supprime la redondance.

## 5. Ce que garantit une clé

Les refus que tu as rencontrés à la page précédente ne sont pas des caprices. Chacun
correspond à une promesse.

| promesse | refus correspondant |
|---|---|
| deux lignes ne portent jamais la même clé primaire | `UNIQUE constraint failed` |
| une clé étrangère désigne toujours une ligne qui existe | `FOREIGN KEY constraint failed` |

Le programme appelle ces promesses des **contraintes d'intégrité**, et en nomme trois.

- **De domaine** : une valeur reste dans l'ensemble prévu pour sa colonne. On n'écrit pas
  `'beaucoup'` dans `vues`.
- **De relation** : la clé primaire est présente et unique.
- **De référence** : la clé étrangère désigne une ligne qui existe.

!!! info "Une clé primaire qu'on choisit, pas qu'on devine"
    Dans la vraie vie, la clé primaire est presque toujours un **numéro donné** à chaque
    ligne, comme nos `id_chaine` et `id_video`, et non une information réelle.

    La raison est qu'une information réelle n'est jamais aussi unique qu'elle en a l'air.
    Deux films peuvent sortir la même année sous le même titre. Deux personnes peuvent
    porter le même nom à la même adresse, et les parents de jumeaux le savent. Et surtout,
    une information réelle **change** : un nom, une adresse, un titre se corrigent, alors
    qu'une clé primaire ne doit jamais changer, puisque d'autres tables la désignent.

    Sois donc critique quand une question te propose un attribut réel comme clé primaire.

!!! question "Exercice 4"
    Pour chacun de ces attributs, dis s'il ferait une bonne clé primaire, et pourquoi.

    1. L'adresse électronique d'un utilisateur.
    2. Le titre d'une vidéo.
    3. Un numéro attribué automatiquement à l'inscription.

??? success "Correction de l'exercice 4"
    1. **Mauvaise.** Elle est unique à un instant donné, mais elle change, et tout ce qui la
       désigne serait à reprendre.
    2. **Mauvaise.** Rien n'empêche deux vidéos de porter le même titre, et un titre se
       corrige.
    3. **Bonne.** Unique par construction, et il ne change jamais.

## 6. Les services d'un SGBD

Le programme ne demande pas de savoir **comment** marche un système de gestion de bases de
données. Il demande d'**identifier** ce qu'il rend comme services. Il y en a quatre.

| service | ce qu'il évite |
|---|---|
| **persistance** | les données survivent à l'arrêt du programme et de la machine |
| **gestion des accès concurrents** | deux personnes qui écrivent en même temps ne se détruisent pas mutuellement |
| **efficacité des requêtes** | une requête sur des millions de lignes répond vite, sans que tu aies à dire comment chercher |
| **sécurisation des accès** | chacun ne voit et ne modifie que ce à quoi il a droit |

!!! question "Exercice 5"
    À quel service manquant correspond chacune de ces situations ?

    1. Deux guichets vendent le même siège de cinéma à la même seconde.
    2. Le fichier des notes disparaît quand le tableur se ferme mal.
    3. N'importe quel élève peut lire les notes de n'importe quel autre.
    4. Une recherche dans un fichier de 2 millions de lignes prend quarante secondes.

??? success "Correction de l'exercice 5"
    1. Gestion des accès concurrents.
    2. Persistance.
    3. Sécurisation des accès.
    4. Efficacité de traitement des requêtes.

!!! question "Exercice 6"
    Tu as manipulé tes requêtes dans une base qui vit **dans ton navigateur**. Lequel des
    quatre services lui manque le plus visiblement ? Comment l'as-tu constaté ?

??? success "Correction de l'exercice 6"
    La **persistance**. Recharger la page remet la base à neuf : rien de ce que tu as écrit
    n'est conservé. C'est d'ailleurs pour cela que tu as pu tout casser sans risque.

!!! info "Pour aller plus loin"
    Les anciennes pages du chapitre, conservées dans [Anciennes pages](ancien/index.md),
    vont plus loin sur plusieurs points, dont certains ne sont pas au programme.
