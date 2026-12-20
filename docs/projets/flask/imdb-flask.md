# Le projet IMDb

Tu reçois une application web qui marche, et qui est incomplète. Elle affiche la liste
des films d'une base IMDb de 299 454 titres, page par page. Tu cliques sur un titre,
elle ouvre la fiche du film.

Sur cette fiche, quatre sections affichent **Rien à afficher** : la note, les genres,
la réalisation et la distribution. Et si tu cliques sur un nom, il ne se passe rien,
parce que la page d'une personne n'existe pas.

Ton travail est de remplir ces quatre sections, puis d'écrire la page qui manque.

!!! danger "Aucune cosmétique"
    Le style de l'application est écrit une fois pour toutes dans `squelette.html.j2`.
    N'y touche pas. Tout ce qui compte ici se passe entre le clic et la base.

## 1. Mettre la base en service

Ton professeur te donne un fichier, `imdb.dump`. Ce n'est pas une base, c'est une
**copie** de base, que seul un serveur sait relire. C'est le même format que le dossier
de SQL City, et les gestes sont les mêmes.

Range-le dans ton répertoire personnel, pas dans ton dépôt : il pèse 80 Mo et il ne
t'appartient pas.

!!! question "Charger le dossier"
    Écris et lance les deux commandes qui mettent cette base en service. Tu les as
    déjà écrites une fois, pour l'enquête de SQL City.

    - la première crée une base vide nommée `imdb`
    - la seconde y rejoue le contenu du fichier `imdb.dump`

    Le chargement prend une trentaine de secondes et n'affiche rien. C'est bon signe :
    ces outils ne parlent que pour signaler une erreur.

??? warning "Correction : les deux commandes"
    ```bash
    psql -h localhost -U postgres -c "CREATE DATABASE imdb;"
    pg_restore -h localhost -U postgres -d imdb --no-owner imdb.dump
    ```

    `--no-owner` dit à `pg_restore` de ne pas chercher à rendre les tables à leur
    propriétaire d'origine, qui n'existe pas sur ta machine.

!!! question "Vérifier avant d'aller plus loin"
    Connecte-toi à la base avec `psql`, puis relève trois choses :

    - le nombre de tables que `\dt` affiche
    - le nombre de lignes de la table `film`
    - ce que `\dn+` écrit dans la colonne `Description`

??? warning "Correction : ce que tu dois trouver"
    ```bash
    psql -h localhost -U postgres -d imdb
    ```

    **Huit** tables, et **299 454** films.

    `\dn+` affiche le crédit obligatoire des données d'IMDb. Il n'est pas dans un
    fichier à côté, il est **dans la base**, et il voyage avec elle quand on la copie.

    Si `\dt` n'affiche aucune table, le chargement a échoué et il faut reprendre à
    `CREATE DATABASE`.

### Les huit tables

| Table | Ce qu'elle contient | Colonnes |
|---|---|---|
| `film` | un film par ligne | `tconst`, `titre`, `titre_original`, `annee`, `duree_minutes` |
| `personne` | une personne par ligne | `nconst`, `nom`, `naissance`, `deces` |
| `note` | la note d'un film | `tconst`, `note_moyenne`, `nb_votes` |
| `genre` | un genre d'un film | `tconst`, `genre` |
| `metier` | un métier d'une personne | `nconst`, `metier` |
| `realisation` | qui a réalisé quoi | `tconst`, `nconst` |
| `scenario` | qui a écrit quoi | `tconst`, `nconst` |
| `participation` | qui fait quoi dans un film | `tconst`, `rang`, `nconst`, `fonction`, `poste`, `personnages` |

`tconst` identifie un film, `nconst` identifie une personne. Ce sont les clés primaires
de `film` et de `personne`, et toutes les autres tables s'y réfèrent.

!!! question "Reconnaître le terrain"
    Trois requêtes à écrire dans `psql`, sur le film `tt0816692`.

    - son titre et son année
    - ses genres
    - les lignes de `participation` qui le concernent, triées par `rang`

    Regarde la colonne `fonction` du troisième résultat, et note les valeurs
    différentes que tu y vois.

??? warning "Correction : reconnaître le terrain"
    ```sql
    SELECT titre, annee FROM film WHERE tconst = 'tt0816692';

    SELECT genre FROM genre WHERE tconst = 'tt0816692';

    SELECT * FROM participation WHERE tconst = 'tt0816692' ORDER BY rang;
    ```

    Le film est `Interstellar`, sorti en 2014, de genres `Adventure` et `Sci-Fi`.

    Ses 21 lignes de `participation` portent dix fonctions différentes :
    `actor`, `actress`, `director`, `writer`, `producer`, `composer`,
    `cinematographer`, `editor`, `casting_director` et `production_designer`.
    La table ne contient donc pas que des acteurs, et c'est la fonction qui le dit.

## 2. Mettre l'application en service

Récupère l'archive et dépose son contenu dans le répertoire `python/` de ton dépôt.

```bash
cd $(nsi dir)/python
curl -O https://mmarchand-nsi.github.io/assets/imdb-flask.zip
unzip imdb-flask.zip
rm imdb-flask.zip
```

Tu obtiens un répertoire `python/imdb/`. Les fichiers `__init__.py` y sont déjà.

L'application a besoin de deux bibliothèques, **Flask** pour le serveur web et
**psycopg** pour parler à PostgreSQL. Depuis la racine de ton dépôt :

```bash
uv add flask "psycopg[binary,pool]"
```

Lance-la, toujours depuis la racine de ton dépôt :

```bash
uv run flask --app imdb.app run --debug
```

Elle écrit l'adresse à laquelle elle répond, `http://127.0.0.1:5000`. Ouvre-la.

!!! warning "Ce terminal reste occupé"
    Tant que l'application tourne, ce terminal ne rend pas la main. Ouvre-en un second
    pour `psql` et pour les tests. `Ctrl+C` arrête le serveur.

    `--debug` relance l'application toute seule à chaque fois que tu enregistres un
    fichier, et affiche l'erreur dans le navigateur au lieu d'une page blanche.

## 3. Le chemin de l'information

Avant de modifier quoi que ce soit, tu vas établir **par où passe un clic**. Tout ce
que tu écriras ensuite se place sur ce chemin.

Crée le fichier `python/imdb/reponses.md`. Les réponses de cette partie s'écrivent
dedans, et elles partent avec `nsi push`.

### 3.1 Observer

!!! question "Trois relevés"
    Affiche la liste, puis clique sur `Interstellar`. Note dans `reponses.md` :

    - l'URL affichée par le navigateur après le clic
    - la ligne que le terminal du serveur vient d'ajouter, recopiée telle quelle
    - dans cette ligne, le mot `GET`, le chemin, et le nombre à trois chiffres

??? warning "Correction : trois relevés"
    L'URL est `http://127.0.0.1:5000/film/tt0816692`.

    Le serveur a écrit une ligne de cette forme :

    ```
    127.0.0.1 - - [20/Dec/2026 16:09:51] "GET /film/tt0816692 HTTP/1.1" 200 -
    ```

    `GET` est la **méthode**, c'est-à-dire ce que le navigateur demande de faire.
    `/film/tt0816692` est le **chemin** demandé. `200` est le **code** de la réponse,
    et il veut dire que tout s'est bien passé.

    Ce journal est le seul endroit où tu vois arriver les requêtes. Garde-le sous les
    yeux pendant tout le projet.

!!! question "Qui a demandé quoi"
    Une ligne `GET /static/favicon.ico` apparaît dans le journal, alors que tu n'as
    cliqué sur rien de tel.

    Explique en une phrase ce qui l'a provoquée.

??? warning "Correction : qui a demandé quoi"
    C'est le navigateur, tout seul, qui réclame l'icône de l'onglet. Elle n'est
    déclenchée par aucun clic.

    Une requête n'est donc pas toujours la conséquence d'une action de l'utilisateur.
    Le navigateur en envoie de lui-même, pour l'icône, pour les images, pour les
    feuilles de style.

### 3.2 L'aller, du clic à la base

Les six étapes ci-dessous sont dans le désordre. Elles décrivent ce qui se passe entre
le moment où tu cliques sur `Interstellar` et le moment où PostgreSQL travaille.

```
A. PostgreSQL exécute la requête et rend des lignes de valeurs.
B. Le navigateur envoie « GET /film/tt0816692 » au serveur.
C. `un_film` prend une connexion à la base et exécute une requête SQL.
D. Flask reconnaît l'URL, choisit la fonction `fiche` et lui passe « tt0816692 ».
E. Tu cliques sur le lien « Interstellar ».
F. `fiche` demande le film au service, en appelant `films_db.un_film`.
```

!!! question "Remettre l'aller dans l'ordre"
    Écris dans `reponses.md` la suite des six lettres, dans l'ordre.

    Pour chacune, écris aussi **où** elle se passe : sur ta machine dans le
    navigateur, ou sur le serveur, ou dans PostgreSQL.

??? warning "Correction : l'aller"
    **E, B, D, F, C, A.**

    | Étape | Où |
    |---|---|
    | E, tu cliques | navigateur |
    | B, la requête part | navigateur, puis le réseau |
    | D, la route est choisie | serveur, `controleurs/films.py` |
    | F, le service est appelé | serveur, `controleurs/films.py` |
    | C, la requête SQL part | serveur, `services/films_db.py` |
    | A, la requête s'exécute | PostgreSQL |

    Les trois dernières étapes se passent toutes sur le serveur, et pourtant dans
    trois fichiers différents. C'est tout le découpage de l'application.

### 3.3 Le retour, de la base à l'écran

```
G. Le navigateur affiche la page.
H. Jinja remplace « {{ film.titre }} » par « Interstellar » et produit du HTML.
I. PostgreSQL rend une ligne de valeurs.
J. Flask renvoie ce HTML dans une réponse HTTP.
K. `fiche` passe l'objet `Film` à `render_template`.
L. `un_film` dépaquette la ligne et fabrique un objet `Film`.
```

!!! question "Remettre le retour dans l'ordre"
    Écris la suite des six lettres.

    Puis réponds à ceci : entre l'étape I et l'étape H, la même information change
    **trois fois** de forme. Nomme ces trois formes.

??? warning "Correction : le retour"
    **I, L, K, H, J, G.**

    Les trois formes successives sont :

    1. une **ligne de valeurs** rendue par PostgreSQL, `('tt0816692', 'Interstellar', 2014, 169)`
    2. un **objet Python**, le `Film` fabriqué par `un_film`
    3. du **texte HTML**, produit par Jinja

    Chaque couche de l'application traduit la forme qu'elle reçoit dans celle que la
    suivante attend. C'est pour cela qu'au-dessus du service, plus rien ne sait que
    les données viennent d'une base.

### 3.4 Où s'exécute Jinja

!!! question "Chercher dans ce que le navigateur reçoit"
    Sur la fiche d'`Interstellar`, affiche le code source reçu par le navigateur avec
    `Ctrl+U`, puis cherche-y `{%` avec `Ctrl+F`.

    - combien d'occurrences trouves-tu ?
    - qu'en déduis-tu sur l'endroit où le code Jinja est exécuté ?

??? warning "Correction : où s'exécute Jinja"
    **Zéro occurrence.**

    Le navigateur ne reçoit jamais de Jinja. Les `{{ ... }}` et les `{% for %}` ont
    tous été exécutés **sur le serveur**, et remplacés par du HTML, avant que la
    réponse ne parte.

    C'est la différence avec le JavaScript, qui lui est envoyé tel quel et s'exécute
    dans le navigateur.

### 3.5 Le chemin complet

Tu peux maintenant vérifier tes deux suites de lettres sur ce diagramme. L'aller est
la moitié haute, le retour la moitié basse.

```mermaid
sequenceDiagram
    box Aqua Ce qu'il se passe sur le client
        participant Utilisateur
        participant Navigateur
    end
    box Aqua Ce qu'il se passe sur le serveur
        participant Flask
        participant Donnees
        participant Jinja
    end

    Utilisateur->>+Navigateur: Clique
    Navigateur->>Navigateur: genereRequete()
    Navigateur->>+Flask: envoi(Requete HTTP)
    Flask->>Flask: Cherche la route a executer
    Flask->>+Donnees: demandeData(parametres)
    Donnees-->>-Flask: data
    Flask->>+Jinja: demandeHTML(data)
    Jinja->>Jinja: traiteTemplate()
    Jinja-->>-Flask: renvoieHTML
    Flask-->>-Navigateur: reponse HTTP contenant le HTML
    Navigateur->>Navigateur: Generation de l'affichage ecran
    Navigateur->>-Utilisateur: affichage
```

## 4. Les quatre couches de l'application

```
python/imdb/
├── app.py                    l'application, et les contrôleurs qu'elle branche
├── database.py               l'adresse de la base, et le pool de connexions
├── modele.py                 la forme des données qui circulent
├── controleurs/
│   ├── films.py              les routes des films, écrites
│   └── personnes.py          aucune route, à écrire (partie 6)
├── services/
│   ├── films_db.py           les requêtes des films, quatre à écrire
│   └── personnes_db.py       deux requêtes à écrire (partie 6)
├── templates/
│   ├── squelette.html.j2     le gabarit commun
│   ├── liste_films.html.j2   la liste
│   ├── detail_film.html.j2   la fiche d'un film
│   └── detail_personne.html.j2   la fiche d'une personne
└── static/
    └── favicon.ico           l'icône de l'onglet
```

| Couche | Où | Ce qu'elle sait faire | Ce qu'elle ignore |
|---|---|---|---|
| Contrôleur | `controleurs/` | lire une URL, appeler, répondre | le SQL et le HTML |
| Service | `services/` | interroger la base | qu'il existe un navigateur |
| Modèle | `modele.py` | porter des valeurs | d'où elles viennent |
| Vue | `templates/` | produire du HTML | d'où viennent les données |

!!! question "Repérer avant d'écrire"
    Ouvre `controleurs/films.py` et `services/films_db.py`, et réponds dans
    `reponses.md` :

    - quelle ligne de `films.py` décide que l'URL `/film/tt0816692` mène à `fiche` ?
    - combien de fonctions `fiche` appelle-t-elle dans `films_db` ?
    - dans `un_film`, à quoi sert le `%s` de la requête SQL, et pourquoi la valeur
      n'est-elle pas écrite directement dans la chaîne ?

??? warning "Correction : repérer avant d'écrire"
    - c'est le décorateur `@films_bp.route("/film/<string:tconst>")`. Le
      `<string:tconst>` dit que ce morceau de l'URL est variable, et qu'il arrive
      dans le paramètre `tconst` de la fonction
    - **cinq** : `un_film`, `note_du_film`, `genres_du_film`, `realisateurs_du_film`
      et `distribution_du_film`. Les quatre dernières ne font encore rien
    - le `%s` est un trou. La valeur est passée à part, dans le tuple
      `(tconst,)`, et c'est `psycopg` qui l'insère en l'échappant. Si on collait la
      valeur dans la chaîne, un `tconst` fabriqué exprès pourrait refermer la chaîne
      SQL et ajouter sa propre instruction. C'est l'**injection SQL**

!!! info "Les tests sont déjà écrits"
    Deux fichiers de test accompagnent les services. Depuis la racine de ton dépôt :

    ```bash
    uv run pytest python/imdb
    ```

    Pour l'instant, **10 passent et 7 échouent**. Les sept qui échouent sont
    exactement les fonctions que tu vas écrire. Ils sont ta façon de savoir que tu as
    fini, et ils interrogent la vraie base.

## 5. Compléter la fiche d'un film

Les quatre fonctions à écrire sont dans `services/films_db.py`, et elles rendent
toutes `None` ou une liste vide. Le contrôleur les appelle déjà, le template affiche
déjà leur résultat : **tu ne touches qu'à ce seul fichier**.

Ton modèle est `un_film`, juste au-dessus. Relis-la avant de commencer.

### 5.1 La note

!!! question "`note_du_film`"
    Écris la requête qui rend `note_moyenne` et `nb_votes` du film demandé, puis
    fabrique l'objet `Note` qui les porte.

    - la table est `note`, et elle a une ligne au plus par film
    - si aucune ligne ne revient, la fonction rend `None`

    Vérifie avec `uv run pytest python/imdb`, puis recharge la fiche d'`Interstellar`.

??? warning "Correction : `note_du_film`"
    ```python
    def note_du_film(tconst: str) -> Note | None:
        """Rend la note du film, ou `None` s'il n'est pas noté."""
        with database.connexion() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    """
                    SELECT note_moyenne, nb_votes
                    FROM note
                    WHERE tconst = %s
                    """,
                    (tconst,),
                )
                ligne = cur.fetchone()
                if ligne is None:
                    return None
                moyenne, votes = ligne
                return Note(moyenne, votes)
    ```

    `fetchone` rend une ligne, ou `None` s'il n'y en a aucune. C'est exactement la
    structure de `un_film`, avec une autre table et deux autres colonnes.

### 5.2 Les genres

!!! question "`genres_du_film`"
    Un film a plusieurs genres, donc la requête rend plusieurs lignes. Écris la
    fonction qui rend la liste de leurs noms, par ordre alphabétique.

    - la table est `genre`, la colonne à lire s'appelle `genre` elle aussi
    - `fetchall` rend toutes les lignes, chacune étant un tuple

??? warning "Correction : `genres_du_film`"
    ```python
    def genres_du_film(tconst: str) -> list[str]:
        """Rend les genres du film, par ordre alphabétique."""
        with database.connexion() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    """
                    SELECT genre
                    FROM genre
                    WHERE tconst = %s
                    ORDER BY genre
                    """,
                    (tconst,),
                )
                genres = []
                for (nom_du_genre,) in cur.fetchall():
                    genres.append(nom_du_genre)
                return genres
    ```

    La virgule de `for (nom_du_genre,)` n'est pas une coquille. Chaque ligne est un
    tuple, même quand la requête ne demande qu'une colonne, et cette écriture en sort
    la seule valeur.

### 5.3 La réalisation

La table `realisation` ne porte que deux colonnes, `tconst` et `nconst`. Elle dit
**qui** a réalisé **quoi**, par des identifiants, et elle ne contient aucun nom.

!!! question "`realisateurs_du_film`"
    Écris la fonction qui rend la liste des `Personne` ayant réalisé ce film, triées
    par nom.

    - il faut joindre `realisation` et `personne` sur `nconst`
    - un objet `Personne` se construit avec `nconst`, `nom`, `naissance`, `deces`,
      dans cet ordre

??? warning "Correction : `realisateurs_du_film`"
    ```python
    def realisateurs_du_film(tconst: str) -> list[Personne]:
        """Rend les personnes qui ont réalisé le film."""
        with database.connexion() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    """
                    SELECT personne.nconst, personne.nom,
                           personne.naissance, personne.deces
                    FROM realisation
                    JOIN personne ON realisation.nconst = personne.nconst
                    WHERE realisation.tconst = %s
                    ORDER BY personne.nom
                    """,
                    (tconst,),
                )
                realisateurs = []
                for nconst, nom, naissance, deces in cur.fetchall():
                    realisateurs.append(Personne(nconst, nom, naissance, deces))
                return realisateurs
    ```

    Le `ON` porte la condition qui **relie** les deux tables, le `WHERE` celle qui
    **filtre** les lignes. Les deux rôles ne se mélangent pas.

### 5.4 La distribution

C'est la table `participation` qui dit qui joue dans quoi. Elle porte toutes les
fonctions, pas seulement les acteurs, et sa colonne `rang` donne l'ordre du générique.

!!! question "`distribution_du_film`"
    Écris la fonction qui rend la liste des `Role` du film, dans l'ordre du générique,
    en ne gardant que les fonctions `actor` et `actress`.

    Un `Role` se construit avec quatre valeurs dans cet ordre : la `Personne`, le
    film, la fonction, les personnages. Ici le film vaut `None`, puisqu'on est déjà
    sur sa page.

??? warning "Correction : `distribution_du_film`"
    ```python
    def distribution_du_film(tconst: str) -> list[Role]:
        """Rend les acteurs et actrices du film, dans l'ordre du générique."""
        with database.connexion() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    """
                    SELECT personne.nconst, personne.nom,
                           personne.naissance, personne.deces,
                           participation.fonction, participation.personnages
                    FROM participation
                    JOIN personne ON participation.nconst = personne.nconst
                    WHERE participation.tconst = %s
                      AND (participation.fonction = 'actor'
                           OR participation.fonction = 'actress')
                    ORDER BY participation.rang
                    """,
                    (tconst,),
                )
                distribution = []
                for nconst, nom, naissance, deces, fonction, personnages in cur.fetchall():
                    personne = Personne(nconst, nom, naissance, deces)
                    distribution.append(Role(personne, None, fonction, personnages))
                return distribution
    ```

    Les parenthèses autour du `OR` ne sont pas facultatives. Sans elles, la condition
    se lirait « ce film et acteur, ou bien actrice de n'importe quel film », et la
    page afficherait toutes les actrices de la base.

!!! question "Vérifier ce que la page montre"
    Recharge la fiche d'`Interstellar`. Les quatre sections sont remplies, et
    `uv run pytest python/imdb` annonce 17 tests passés.

    Compare le nombre de noms affichés sous **Distribution** avec le nombre de lignes
    que `SELECT * FROM participation WHERE tconst = 'tt0816692'` rend dans `psql`.
    Explique l'écart en une phrase.

??? warning "Correction : vérifier ce que la page montre"
    **10 noms affichés, 21 lignes dans la table.**

    Les 11 lignes manquantes sont les autres fonctions, de `director` à
    `production_designer`. C'est le `OR` de la requête qui les écarte.

## 6. La page d'une personne

Sur la fiche d'un film, les noms ne mènent nulle part. Tu vas écrire la page qui
manque, et cette fois tu touches aux **trois** couches.

Le template `detail_personne.html.j2` est déjà écrit. Il attend deux variables,
`personne` et `filmographie`.

### 6.1 Le service

!!! question "`personnes_db.py`"
    Écris les deux fonctions du fichier `services/personnes_db.py`.

    - `une_personne` rend la `Personne` d'identifiant `nconst`, ou `None`
    - `filmographie` rend la liste de ses `Role`, du film le plus récent au plus
      ancien. Un `Role` porte ici un film et pas de personne

    Les tests de `personnes_db_test.py` disent quand c'est fait.

??? warning "Correction : `personnes_db.py`"
    ```python
    def une_personne(nconst: str) -> Personne | None:
        """Rend la personne d'identifiant `nconst`, ou `None` si elle n'existe pas."""
        with database.connexion() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    """
                    SELECT nconst, nom, naissance, deces
                    FROM personne
                    WHERE nconst = %s
                    """,
                    (nconst,),
                )
                ligne = cur.fetchone()
                if ligne is None:
                    return None
                nconst, nom, naissance, deces = ligne
                return Personne(nconst, nom, naissance, deces)


    def filmographie(nconst: str) -> list[Role]:
        """Rend ce que cette personne a fait, du film le plus récent au plus ancien."""
        with database.connexion() as conn:
            with conn.cursor() as cur:
                cur.execute(
                    """
                    SELECT film.tconst, film.titre, film.annee, film.duree_minutes,
                           participation.fonction, participation.personnages
                    FROM participation
                    JOIN film ON participation.tconst = film.tconst
                    WHERE participation.nconst = %s
                    ORDER BY film.annee DESC, film.titre
                    """,
                    (nconst,),
                )
                roles = []
                for tconst, titre, annee, duree, fonction, personnages in cur.fetchall():
                    film = Film(tconst, titre, annee, duree)
                    roles.append(Role(None, film, fonction, personnages))
                return roles
    ```

    C'est la jointure de la partie 5.4, prise par l'autre bout : on partait d'un film
    pour trouver des personnes, on part d'une personne pour trouver des films. La
    table `participation` est la même.

### 6.2 La route

Le fichier `controleurs/personnes.py` contient le blueprint et rien d'autre. Il est
déjà branché dans `app.py` avec le préfixe `/personne`, ce qui veut dire qu'une route
`/<string:nconst>` écrite ici répondra à l'URL `/personne/nm0000190`.

!!! question "Écrire la route"
    Écris la route qui affiche la fiche d'une personne. Ton modèle est `fiche` dans
    `controleurs/films.py`.

    - la fonction doit s'appeler `fiche`
    - elle répond 404 quand la personne n'existe pas
    - elle passe `personne` et `filmographie` au template `detail_personne.html.j2`

    Vérifie sur `http://127.0.0.1:5000/personne/nm0000190`.

??? warning "Correction : écrire la route"
    ```python
    @personnes_bp.route("/<string:nconst>")
    def fiche(nconst: str):
        """La fiche d'une personne, identifiée par son `nconst`."""
        personne = personnes_db.une_personne(nconst)
        if personne is None:
            abort(404)

        return render_template(
            "detail_personne.html.j2",
            personne=personne,
            filmographie=personnes_db.filmographie(nconst),
        )
    ```

    Les trois gestes sont les mêmes que pour un film : lire le paramètre de l'URL,
    demander les données au service, passer les données au template. Le contrôleur
    n'écrit ni SQL ni HTML.

### 6.3 Relier les deux pages

Les noms de la fiche d'un film ne sont toujours pas cliquables, parce que le template
affiche du texte et pas un lien.

!!! question "Rendre les noms cliquables"
    Dans `templates/detail_film.html.j2`, transforme les noms des sections
    **Réalisation** et **Distribution** en liens vers la fiche de la personne.

    Le modèle est dans `liste_films.html.j2`, où le titre d'un film est déjà un lien.
    L'adresse ne s'écrit pas à la main : `url_for` la fabrique à partir du nom de la
    route, ici `personnes.fiche`.

??? warning "Correction : rendre les noms cliquables"
    Dans la section **Réalisation** :

    ```html
    <li><a href="{{ url_for('personnes.fiche', nconst=p.nconst) }}">{{ p.nom or "Nom inconnu" }}</a></li>
    ```

    Dans la section **Distribution** :

    ```html
    <td>
      <a href="{{ url_for('personnes.fiche', nconst=role.personne.nconst) }}">
        {{ role.personne.nom or "Nom inconnu" }}
      </a>
    </td>
    ```

    `personnes.fiche` se lit « la fonction `fiche` du blueprint `personnes` ». Si tu
    renommes la route demain, `url_for` suivra, alors qu'une adresse écrite à la main
    cassera en silence.

!!! question "Le tour complet"
    Pars de la liste, ouvre `Interstellar`, clique sur `Christopher Nolan`, puis sur
    un de ses films, puis sur un de ses acteurs.

    Sur la fiche de Nolan, le même film apparaît **trois fois**. Explique pourquoi.

??? warning "Correction : le tour complet"
    Parce que `participation` porte **une ligne par fonction**, et que Nolan est à la
    fois réalisateur, scénariste et producteur de ce film. La filmographie affiche ses
    lignes de participation, pas ses films.

    Ce n'est pas une erreur de ta requête. C'est ce que la table contient, et la page
    le montre honnêtement.

## 7. Pour aller plus loin

Ces trois ajouts ne sont pas exigés. Chacun se fait dans les couches que tu connais
maintenant.

!!! question "Les scénaristes"
    La section **Réalisation** a une jumelle qui n'existe pas, celle des scénaristes.
    La table est `scenario`, et elle a exactement la forme de `realisation`.

    Ajoute la fonction au service, l'appel dans le contrôleur, et la section dans le
    template.

!!! question "Les métiers d'une personne"
    La table `metier` donne les métiers déclarés d'une personne. Affiche-les sur sa
    fiche, sous la forme des étiquettes déjà employées pour les genres d'un film.

!!! question "Chercher un film par son titre"
    Ajoute un champ de recherche sur la liste. Le formulaire envoie sa saisie dans
    l'URL, et le contrôleur la lit comme il lit déjà `page`.

    La requête SQL compare avec `LIKE`, que tu as rencontré à SQL City, et le motif se
    construit en Python, pas dans la chaîne SQL.

---

!!! info "D'où viennent ces données"
    Information courtesy of IMDb (https://www.imdb.com). Used with permission.

    Extrait des IMDb Non-Commercial Datasets, filtré sur les longs métrages non
    adultes sortis après 2010. Usage personnel et non commercial seulement, et la
    redistribution de ces données est interdite : le fichier `imdb.dump` ne se
    partage pas.
