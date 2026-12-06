# 2. Mettre un programme sur la carte

Tu vas installer ton premier programme, puis comprendre le chemin qu'il parcourt. Le programme est volontairement minuscule : ce qui t'intéresse ici, c'est le chemin, pas le code.

## Le programme

Crée un fichier `a.py` dans le répertoire de l'activité :

```python
from microbit import display

display.scroll("A")
```

Puis, dans le terminal où le venv est activé, deux commandes. La première retrouve la lettre du lecteur, la seconde installe le programme dedans.

```
Get-Volume
uflash a.py D:\
```

Remplace `D` par la lettre que `Get-Volume` t'a donnée, et garde l'antislash final : sans lui, la commande écrit à côté. Compte environ **huit secondes** : elle envoie sur la carte un fichier d'environ **640 ko**.

!!! question "Ce que la copie déclenche"
    Pendant que la commande travaille, observe la carte et note sur ton cahier :

    - ce que fait la petite lumière jaune au dos
    - ce qui se passe à la fin, sans que tu touches à rien.

Copier un fichier n'a d'habitude **aucun effet** dans le monde réel. Ici, la carte s'éteint, se rallume toute seule, et exécute. Le programme permanent dont tu as lu le numéro de version a relevé la boîte aux lettres, reconnu un programme, l'a installé, puis a redémarré le processeur.

!!! info "Un système de fichiers n'est pas une boîte de rangement"
    C'est ce que cette séance doit te laisser. Copier un fichier **quelque part** peut déclencher quelque chose. Des fichiers de ton ordinateur se comportent de la même façon : écrire dedans parle à du matériel, pas à un disque.

## Où va le reste du fichier

Tu as copié environ 640 ko sur une carte dont la mémoire fait 256 ko. Le fichier que `uflash` fabrique ne contient pas que ton programme : il contient **l'interpréteur Python** de la carte, et ton programme ajouté dedans. Le programme permanent n'en garde que ce qui le concerne.

C'est pour cela que la commande est lente, et c'est le point de départ de la suite : si l'interpréteur est déjà sur la carte, pourquoi le renvoyer à chaque fois ?

## Changer le programme sans réinstaller l'interpréteur

La carte porte un petit système de fichiers, et l'interpréteur y cherche au démarrage un fichier nommé `main.py`. S'il le trouve, c'est **lui** qu'il exécute.

L'outil `ufs` dépose, liste et supprime des fichiers sur la carte, par la ligne série, **sans rien réinstaller**. Compte moins d'une seconde.

Crée un second fichier `b.py` :

```python
from microbit import display

display.scroll("B")
```

!!! question "Prédis les cinq gestes"
    Écris sur ton cahier, pour chacun des cinq gestes ci-dessous, **quelle lettre la carte affichera** après le redémarrage.

    1. `uflash a.py D:\`
    2. `ufs put b.py main.py`
    3. `ufs ls`
    4. `ufs rm main.py`
    5. `uflash a.py D:\` à nouveau, puis `ufs ls`

    **Ne fais rien sur la machine tant que tu n'as pas écrit ta réponse.**

```
uflash a.py D:\
ufs put b.py main.py
ufs ls
ufs rm main.py
```

`ufs` ne demande pas la lettre du lecteur, parce qu'il ne passe pas par lui : il parle à la carte par la ligne série, l'autre adresse que tu as relevée en séance 1.

Pour relancer le programme sans débrancher la carte, appuie sur le bouton `RESET` au dos.

??? tip "Indice"
    Les deux outils n'écrivent pas au même endroit. `uflash` remplace tout. `ufs` ne touche qu'au système de fichiers.

??? question "Avant d'ouvrir la correction"
    En une phrase, sur ton cahier : parmi les cinq gestes, lequel t'a surpris, et qu'est-ce que tu croyais ?

??? warning "Correction : il y a deux couches"
    | geste | ce que la carte affiche |
    |---|---|
    | `uflash a.py D:\` | `A` |
    | `ufs put b.py main.py` | `B` |
    | `ufs ls` | elle répond `main.py` |
    | `ufs rm main.py` | `A` revient |
    | `uflash a.py D:\` à nouveau, puis `ufs ls` | `A`, et la liste est **vide** |

    Le programme flashé est **dessous**, le `main.py` déposé est **dessus**, et c'est celui du dessus qui s'exécute. Supprimer `main.py` ne désinstalle rien : le programme de dessous reparaît.

    La dernière ligne est la plus importante : un nouveau `uflash` **vide le système de fichiers**. Ton `main.py` est perdu.

!!! warning "La conséquence, et elle est pratique"
    On flashe **une fois**, en début de séance. Ensuite on ne dépose plus que des fichiers avec `ufs put`.

    C'est huit secondes contre moins d'une, et surtout reflasher **efface** ton travail déposé.

## Ce que tu dois savoir refaire

- Retrouver la lettre du lecteur, puis installer un programme dessus, et dire ce qui fait redémarrer la carte.
- Remplacer le programme sans réinstaller l'interpréteur, et expliquer la différence entre les deux gestes.
- Dire ce que `uflash` détruit et ce que `ufs rm` détruit.
