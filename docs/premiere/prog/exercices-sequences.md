# Exercices sur les séquences

!!! abstract "Comment travailler cette page"
    Chaque exercice est donné en **deux blocs** : les squelettes, avec leur signature typée et leur docstring, et les **tests** qui disent ce qu'on attend. Tu n'as donc jamais à deviner le contrat, il est écrit.

    Tes fonctions vont dans `sequences.py`, leurs tests dans `sequences_test.py` posé à côté. C'est la convention de la page [Spécification et tests](../prog-bases/specification-tests.md), avec un autre nom de module.

    L'ordre de travail est toujours le même :

    1. **Lis** la docstring et les `assert`. Que doit renvoyer la fonction ? Que doit-elle faire du cas vide ?
    2. **Prédis** le résultat de chaque `assert` à la main, avant de coder.
    3. **Écris** le code, en remplaçant le `pass`.
    4. Lance `uv run pytest` pour te contrôler. Un test qui échoue te dit exactement quel cas tu as manqué.

    Un exercice n'est fini que quand **tous** ses tests passent, cas limites compris. Trouver soi-même qu'on s'est trompé, c'est le but de l'exercice, pas un échec.

## Exercices sur les séquences en Python

!!! question "Exercice 1 : Création et accès"
    1. Créer une liste `temperatures` contenant les températures suivantes : 18.5, 20.0, 19.3, 21.2, 17.8
    2. Afficher la première température
    3. Afficher la dernière température
    4. Afficher la température du milieu (3ème élément)

!!! question "Exercice 2 : Longueur et indices"
    1. Créer un tuple `jours` contenant : "lundi", "mardi", "mercredi", "jeudi", "vendredi"
    2. Afficher le nombre de jours dans ce tuple
    3. Afficher le jour à l'indice 2
    4. Afficher le dernier jour en utilisant un indice négatif

!!! question "Exercice 3 : Slicing (tranches)"
    Soit la liste `notes = [12, 15, 8, 14, 16, 11, 13]`:

    1. Extraire les 3 premières notes
    2. Extraire les 2 dernières notes
    3. Extraire les notes de l'indice 2 à 4 (inclus)
    4. Extraire toutes les notes sauf la première et la dernière

!!! question "Exercice 4 : Modification de listes"
    1. Créer une liste `fruits = ["pomme", "banane", "orange"]`
    2. Remplacer "banane" par "kiwi"
    4. Afficher la liste finale

!!! question "Exercice 5 : Concaténation"
    1. Créer deux listes : `nombres1 = [1, 2, 3]` et `nombres2 = [4, 5, 6]`
    2. Créer une nouvelle liste `tous_nombres` qui combine les deux listes
    3. Afficher le résultat

!!! question "Exercice 6 : Répétition"
    1. Créer une liste contenant 60 fois le nombre 0
    2. Créer un tuple contenant 42 fois la chaîne "NSI"
    3. Afficher les résultats

!!! question "Exercice 7 : Test d'appartenance"
    Soit `prenoms = ["Alice", "Bob", "Charlie", "David"]`

    1. Vérifier si "Bob" est dans la liste
    2. Vérifier si "Eve" est dans la liste
    3. Afficher les résultats avec des messages explicites

!!! question "Exercice 8 : Fonctions natives min, max, sum"
    Soit `scores = [85, 92, 78, 95, 88]`

    1. Afficher le score minimum
    2. Afficher le score maximum
    3. Calculer et afficher la somme des scores
    4. Calculer et afficher la moyenne des scores

!!! question "Exercice 9 : Immuabilité des tuples"
    1. Créer un tuple `coordonnees = (3, 7)`
    2. Essayer de modifier le premier élément (observer l'erreur)
    3. Créer un nouveau tuple `nouvelles_coord` avec des valeurs différentes
    4. Expliquer dans un commentaire pourquoi on ne peut pas modifier un tuple

!!! question "Exercice 10 : Mini-projet - Bulletin de notes"
    Créer un programme qui :

    1. Stocke dans une liste les notes suivantes : 14, 16, 12, 15, 13
    2. Stocke dans un tuple les coefficients : 1, 2, 1, 1, 2
    3. Calcule la moyenne pondérée (sans boucle, en accédant directement aux indices)
    - Formule : (note0×coef0 + note1×coef1 + ...) / (somme des coefficients)
    4. Affiche la moyenne avec un message approprié


## Fonctions avec des séquences


!!! hint "Lancer les tests"
    Copie les deux blocs de chaque exercice dans tes deux fichiers, `sequences.py` et `sequences_test.py`, puis, depuis la racine de ton dépôt :

    ```bash
    uv run pytest
    ```

    ou le panneau **Tests** de VSCode, l'icône en forme de fiole, qui les trouve tout seul.

    Tant qu'une fonction n'est pas écrite, son test échoue en annonçant `assert None == ...`. C'est attendu : `pass` ne renvoie rien, et `None` n'est égal à rien. Les échecs disparaissent un par un, à mesure que tu écris.

    Pour ne travailler que sur une fonction, `uv run pytest -k premier_element` ne joue que les tests dont le nom contient ce mot. Inutile donc de mettre les autres de côté.


!!! question "Exercice 1 : Fonctions d'accès aux éléments"
    Écrire les fonctions suivantes :

    ```python title="sequences.py"
    def premier_element(sequence: list) -> int | float | str:
        """Renvoie le premier élément d'une séquence"""
        pass

    def dernier_element(sequence: list) -> int | float | str:
        """Renvoie le dernier élément"""
        pass

    def element_milieu(sequence: list) -> int | float | str:
        """Renvoie l'élément du milieu (longueur impaire)"""
        pass
    ```

    ```python title="sequences_test.py"
    from sequences import premier_element, dernier_element, element_milieu


    def test_premier_element() -> None:
        assert premier_element([18.5, 20.0, 19.3]) == 18.5
        assert premier_element(['a', 'b', 'c']) == 'a'


    def test_dernier_element() -> None:
        assert dernier_element([18.5, 20.0, 19.3]) == 19.3
        assert dernier_element([1, 2, 3, 4, 5]) == 5


    def test_element_milieu() -> None:
        assert element_milieu([18.5, 20.0, 19.3, 21.2, 17.8]) == 19.3
        assert element_milieu([1, 2, 3]) == 2
    ```

!!! question "Exercice 2 : Fonctions de vérification"
    Écrire les fonctions suivantes :

    ```python title="sequences.py"
    def est_vide(sequence: list | tuple) -> bool:
        """Renvoie True si la séquence est vide, False sinon"""
        pass

    def longueur_paire(sequence: list | tuple) -> bool:
        """Renvoie True si la longueur est paire"""
        pass

    def contient(sequence: list | tuple, element: int | float | str) -> bool:
        """Renvoie True si l'élément est dans la séquence"""
        pass
    ```

    ```python title="sequences_test.py"
    from sequences import est_vide, longueur_paire, contient


    def test_est_vide() -> None:
        assert est_vide([]) == True
        assert est_vide([1, 2, 3]) == False
        assert est_vide(()) == True


    def test_longueur_paire() -> None:
        assert longueur_paire([1, 2, 3, 4]) == True
        assert longueur_paire([1, 2, 3]) == False
        assert longueur_paire([]) == True


    def test_contient() -> None:
        assert contient([1, 2, 3], 2) == True
        assert contient([1, 2, 3], 5) == False
        assert contient(['a', 'b', 'c'], 'b') == True
    ```

!!! question "Exercice 3 : Fonctions de découpage"
    Écrire les fonctions suivantes :

    ```python title="sequences.py"
    def trois_premiers(sequence: list) -> list:
        """Renvoie les 3 premiers éléments"""
        pass

    def deux_derniers(sequence: list) -> list:
        """Renvoie les 2 derniers éléments"""
        pass

    def sans_extremes(sequence: list) -> list:
        """Renvoie la séquence sans le premier et le dernier élément"""
        pass
    ```

    ```python title="sequences_test.py"
    from sequences import trois_premiers, deux_derniers, sans_extremes


    def test_trois_premiers() -> None:
        assert trois_premiers([12, 15, 8, 14, 16, 11, 13]) == [12, 15, 8]
        assert trois_premiers([1, 2, 3, 4, 5]) == [1, 2, 3]


    def test_deux_derniers() -> None:
        assert deux_derniers([12, 15, 8, 14, 16, 11, 13]) == [11, 13]
        assert deux_derniers([1, 2, 3, 4, 5]) == [4, 5]


    def test_sans_extremes() -> None:
        assert sans_extremes([12, 15, 8, 14, 16, 11, 13]) == [15, 8, 14, 16, 11]
        assert sans_extremes([1, 2, 3, 4]) == [2, 3]
    ```

!!! question "Exercice 4 : Fonctions de statistiques simples"
    Écrire les fonctions suivantes :

    ```python title="sequences.py"
    def minimum(sequence: list[int | float]) -> int | float:
        """Renvoie le plus petit élément"""
        pass

    def maximum(sequence: list[int | float]) -> int | float:
        """Renvoie le plus grand élément"""
        pass

    def etendue(sequence: list[int | float]) -> int | float:
        """Renvoie la différence entre le max et le min"""
        pass

    def moyenne(sequence: list[int | float]) -> float:
        """Calcule la moyenne des éléments"""
        pass
    ```

    ```python title="sequences_test.py"
    from sequences import minimum, maximum, etendue, moyenne


    def test_minimum() -> None:
        assert minimum([85, 92, 78, 95, 88]) == 78
        assert minimum([3.5, 2.1, 4.8]) == 2.1


    def test_maximum() -> None:
        assert maximum([85, 92, 78, 95, 88]) == 95
        assert maximum([3.5, 2.1, 4.8]) == 4.8


    def test_etendue() -> None:
        assert etendue([85, 92, 78, 95, 88]) == 17
        assert etendue([10, 20, 30]) == 20


    def test_moyenne() -> None:
        assert moyenne([85, 92, 78, 95, 88]) == 87.6
        assert moyenne([10, 20, 30]) == 20.0
    ```

!!! question "Exercice 5 : Fonctions de création"
    Écrire les fonctions suivantes :

    ```python title="sequences.py"
    def creer_liste_zeros(n: int) -> list[int]:
        """Renvoie une liste de n zéros"""
        pass

    def creer_liste_constante(n: int, valeur: int | float | str) -> list:
        """Renvoie une liste de n fois la même valeur"""
        pass

    def concatener(seq1: list, seq2: list) -> list:
        """Renvoie la concaténation de deux séquences"""
        pass
    ```

    ```python title="sequences_test.py"
    from sequences import creer_liste_zeros, creer_liste_constante, concatener


    def test_creer_liste_zeros() -> None:
        assert creer_liste_zeros(5) == [0, 0, 0, 0, 0]
        assert creer_liste_zeros(3) == [0, 0, 0]


    def test_creer_liste_constante() -> None:
        assert creer_liste_constante(4, 7) == [7, 7, 7, 7]
        assert creer_liste_constante(3, 'NSI') == ['NSI', 'NSI', 'NSI']


    def test_concatener() -> None:
        assert concatener([1, 2, 3], [4, 5, 6]) == [1, 2, 3, 4, 5, 6]
        assert concatener(['a', 'b'], ['c', 'd']) == ['a', 'b', 'c', 'd']
    ```

!!! question "Exercice 6 : Fonctions de modification"
    Écrire les fonctions suivantes :

    ```python title="sequences.py"
    def remplacer_premier(liste: list, nouvelle_valeur: int | float | str) -> list:
        """Remplace le premier élément et renvoie la liste modifiée"""
        pass

    def remplacer_dernier(liste: list, nouvelle_valeur: int | float | str) -> list:
        """Remplace le dernier élément"""
        pass

    def ajouter_element(liste: list, element: int | float | str) -> list:
        """Ajoute un élément à la fin et renvoie la liste"""
        pass
    ```

    ```python title="sequences_test.py"
    from sequences import remplacer_premier, remplacer_dernier, ajouter_element


    def test_remplacer_premier() -> None:
        assert remplacer_premier([1, 2, 3], 10) == [10, 2, 3]
        assert remplacer_premier(['a', 'b', 'c'], 'z') == ['z', 'b', 'c']


    def test_remplacer_dernier() -> None:
        assert remplacer_dernier([1, 2, 3], 10) == [1, 2, 10]
        assert remplacer_dernier(['a', 'b', 'c'], 'z') == ['a', 'b', 'z']


    def test_ajouter_element() -> None:
        assert ajouter_element([1, 2, 3], 4) == [1, 2, 3, 4]
        assert ajouter_element(['a', 'b'], 'c') == ['a', 'b', 'c']
    ```

!!! question "Exercice 7 : Fonctions de comparaison"
    Écrire les fonctions suivantes :

    ```python title="sequences.py"
    def meme_longueur(seq1: list | tuple, seq2: list | tuple) -> bool:
        """Renvoie True si les deux séquences ont la même longueur"""
        pass

    def plus_longue(seq1: list, seq2: list) -> list:
        """Renvoie la séquence la plus longue"""
        pass

    def ont_element_commun(seq1: list, seq2: list) -> bool:
        """Renvoie True si au moins un élément est présent dans les deux séquences"""
        pass
    ```

    ```python title="sequences_test.py"
    from sequences import meme_longueur, plus_longue, ont_element_commun


    def test_meme_longueur() -> None:
        assert meme_longueur([1, 2, 3], [4, 5, 6]) == True
        assert meme_longueur([1, 2], [3, 4, 5]) == False
        assert meme_longueur((1, 2), [3, 4]) == True


    def test_plus_longue() -> None:
        assert plus_longue([1, 2, 3], [4, 5]) == [1, 2, 3]
        assert plus_longue([1], [2, 3, 4, 5]) == [2, 3, 4, 5]


    def test_ont_element_commun() -> None:
        assert ont_element_commun([1, 2, 3], [3, 4, 5]) == True
        assert ont_element_commun([1, 2], [3, 4]) == False
        assert ont_element_commun(['a', 'b'], ['b', 'c']) == True
    ```

!!! question "Exercice 8 : Fonctions avec indices"
    Écrire les fonctions suivantes :

    ```python title="sequences.py"
    def element_a_position(sequence: list, position: int) -> int | float | str | None:
        """Renvoie l'élément à la position donnée, None si position invalide"""
        pass

    def echanger_extremes(liste: list) -> list:
        """Échange le premier et le dernier élément"""
        pass

    def inverser_paire(liste: list) -> list:
        """Inverse les deux premiers éléments"""
        pass
    ```

    ```python title="sequences_test.py"
    from sequences import element_a_position, echanger_extremes, inverser_paire


    def test_element_a_position() -> None:
        assert element_a_position([10, 20, 30, 40], 2) == 30
        assert element_a_position([10, 20, 30], 5) is None
        assert element_a_position(['a', 'b', 'c'], 0) == 'a'


    def test_echanger_extremes() -> None:
        assert echanger_extremes([1, 2, 3, 4, 5]) == [5, 2, 3, 4, 1]
        assert echanger_extremes(['a', 'b', 'c']) == ['c', 'b', 'a']


    def test_inverser_paire() -> None:
        assert inverser_paire([1, 2, 3, 4]) == [2, 1, 3, 4]
        assert inverser_paire(['a', 'b', 'c']) == ['b', 'a', 'c']
    ```

!!! question "Exercice 9 : Fonctions de validation"
    Écrire les fonctions suivantes :

    ```python title="sequences.py"
    def tous_positifs(sequence: list[int | float]) -> bool:
        """Vérifie que tous les nombres sont positifs"""
        pass

    def au_moins_un_negatif(sequence: list[int | float]) -> bool:
        """Vérifie s'il y a au moins un nombre négatif"""
        pass

    def dans_intervalle(sequence: list[int | float], min_val: int | float, max_val: int | float) -> bool:
        """Vérifie que tous les éléments sont entre min_val et max_val"""
        pass
    ```

    ```python title="sequences_test.py"
    from sequences import tous_positifs, au_moins_un_negatif, dans_intervalle


    def test_tous_positifs() -> None:
        assert tous_positifs([1, 2, 3, 4]) == True
        assert tous_positifs([1, -2, 3]) == False
        assert tous_positifs([0, 5, 10]) == True


    def test_au_moins_un_negatif() -> None:
        assert au_moins_un_negatif([5, -3, 12, 8]) == True
        assert au_moins_un_negatif([1, 2, 3]) == False
        assert au_moins_un_negatif([0, -1, 5]) == True


    def test_dans_intervalle() -> None:
        assert dans_intervalle([5, 8, 12, 15], 0, 20) == True
        assert dans_intervalle([5, -3, 12], 0, 20) == False
        assert dans_intervalle([10, 12, 15], 10, 15) == True
    ```


!!! question "Exercice 11 : Fonctions avancées - Coordonnées 2D"

    Créer un système de gestion de points dans un plan :

    ```python title="sequences.py"
    def creer_point(x: float, y: float) -> tuple[float, float]:
        """Crée un point sous forme de tuple (x, y)"""
        pass

    def abscisse(point: tuple[float, float]) -> float:
        """Renvoie l'abscisse du point"""
        pass

    def ordonnee(point: tuple[float, float]) -> float:
        """Renvoie l'ordonnée du point"""
        pass

    def distance_origine(point: tuple[float, float]) -> float:
        """Calcule la distance du point à l'origine"""
        # Utiliser la formule: racine(x² + y²)
        pass

    def milieu(point1: tuple[float, float], point2: tuple[float, float]) -> tuple[float, float]:
        """Calcule le point milieu entre deux points"""
        pass

    def creer_rectangle(point1: tuple[float, float], point2: tuple[float, float]) -> list[tuple[float, float]]:
        """Crée une liste de 4 points formant un rectangle"""
        # Les deux points donnés sont des coins opposés
        pass
    ```

    ```python title="sequences_test.py"
    from sequences import creer_point, abscisse, ordonnee, distance_origine, milieu
    from sequences import creer_rectangle


    def test_creer_point() -> None:
        assert creer_point(3.0, 4.0) == (3.0, 4.0)
        assert creer_point(-2.5, 1.5) == (-2.5, 1.5)


    def test_abscisse() -> None:
        assert abscisse((3.0, 4.0)) == 3.0
        assert abscisse((-2.5, 1.5)) == -2.5


    def test_ordonnee() -> None:
        assert ordonnee((3.0, 4.0)) == 4.0
        assert ordonnee((-2.5, 1.5)) == 1.5


    def test_distance_origine() -> None:
        assert distance_origine((3.0, 4.0)) == 5.0
        assert distance_origine((0.0, 0.0)) == 0.0


    def test_milieu() -> None:
        assert milieu((0.0, 0.0), (4.0, 6.0)) == (2.0, 3.0)
        assert milieu((1.0, 2.0), (3.0, 4.0)) == (2.0, 3.0)


    def test_creer_rectangle() -> None:
        assert creer_rectangle((0.0, 0.0), (2.0, 3.0)) == [
            (0.0, 0.0), (2.0, 0.0), (2.0, 3.0), (0.0, 3.0)]
    ```

!!! question "Exercice 12 : Fonctions de formatage"

    Écrire les fonctions suivantes :

    ```python title="sequences.py"
    def formater_liste(sequence: list) -> str:
        """Renvoie une chaîne du type: '[elem1, elem2, elem3]'"""
        pass

    def creer_email(prenom: str, nom: str, domaine: str) -> str:
        """Crée une adresse email"""
        # Penser à utiliser .lower() pour mettre en minuscules
        pass
    ```

    ```python title="sequences_test.py"
    from sequences import formater_liste, creer_email


    def test_formater_liste() -> None:
        assert formater_liste([1, 2, 3]) == '[1, 2, 3]'
        assert formater_liste(['a', 'b']) == '[a, b]'


    def test_creer_email() -> None:
        assert creer_email("Jean", "Dupont", "lycee.fr") == 'jean.dupont@lycee.fr'
        assert creer_email("Marie", "Martin", "ecole.org") == 'marie.martin@ecole.org'
    ```

!!! question "Exercice 13 : Fonctions avec tuples de taille fixe"

    ```python title="sequences.py"
    def creer_date(jour: int, mois: int, annee: int) -> tuple[int, int, int]:
        """Crée un tuple représentant une date"""
        pass

    def jour_de(date: tuple[int, int, int]) -> int:
        """Extrait le jour d'une date"""
        pass

    def mois_de(date: tuple[int, int, int]) -> int:
        """Extrait le mois d'une date"""
        pass

    def annee_de(date: tuple[int, int, int]) -> int:
        """Extrait l'année d'une date"""
        pass

    def date_valide(date: tuple[int, int, int]) -> bool:
        """Vérifie si une date est valide (jours entre 1-31, mois entre 1-12)"""
        pass
    ```

    ```python title="sequences_test.py"
    from sequences import creer_date, jour_de, mois_de, annee_de, date_valide


    def test_creer_date() -> None:
        assert creer_date(15, 3, 2024) == (15, 3, 2024)
        assert creer_date(1, 1, 2000) == (1, 1, 2000)


    def test_jour_de() -> None:
        assert jour_de((15, 3, 2024)) == 15
        assert jour_de((1, 12, 2023)) == 1


    def test_mois_de() -> None:
        assert mois_de((15, 3, 2024)) == 3
        assert mois_de((1, 12, 2023)) == 12


    def test_annee_de() -> None:
        assert annee_de((15, 3, 2024)) == 2024
        assert annee_de((1, 12, 2023)) == 2023


    def test_date_valide() -> None:
        assert date_valide((15, 3, 2024)) == True
        assert date_valide((32, 1, 2024)) == False
        assert date_valide((15, 13, 2024)) == False
        assert date_valide((0, 5, 2024)) == False
    ```

