# 1. Découvrir la carte

Tu as devant toi une carte **micro:bit**, un support avec des broches, et une bande de vingt LED. Dans cette première séance, tu ne programmes rien : tu regardes ce que la carte **dit d'elle-même** quand on la branche.

Tout se fait depuis **VS Code côté Windows**, avec un terminal ouvert dans le répertoire de l'activité.

!!! info "L'installation, une seule fois"
    Dans le terminal du répertoire de l'activité :

    ```
    uv venv
    .venv\Scripts\activate
    uv pip install uflash==1.3.0 microfs
    ```

    La deuxième ligne est à retaper à chaque nouveau terminal. Tu sais qu'elle a marché quand `(.venv)` apparaît au début de la ligne.

## Un câble, plusieurs rôles

Branche la carte. Windows la fait apparaître comme un **disque**, avec une lettre : `D:`, `E:`, cela dépend du poste.

Ce disque contient deux fichiers, dont `DETAILS.TXT`. C'est la carte qui l'écrit, pour se présenter.

!!! question "Lis la carte"
    Ouvre `DETAILS.TXT` dans VS Code et relève sur ton cahier :

    - la ligne `USB Interfaces`, et combien de rôles différents elle annonce
    - la ligne `Interface Version`
    - les quatre premiers chiffres de la ligne `Unique ID`.

Les quatre premiers chiffres de l'identifiant disent quel modèle tu as : `9900` et `9901` sont des cartes de première génération, `9903` et `9904` de seconde génération.

!!! info "Ce que `USB Interfaces` annonce"
    `MSD` veut dire *mass storage device*, un disque. `CDC` est une **ligne série**, par laquelle la carte peut t'envoyer du texte. `HID` est un périphérique d'entrée, comme un clavier. `WebUSB` permet à un navigateur de lui parler.

    Un seul objet, un seul câble, et quatre rôles en même temps. Le disque et la ligne série ont même chacun leur adresse : `D:` d'un côté, un port `COM` de l'autre.

## La carte a deux logiciels, et tu n'écris que l'un des deux

La ligne `Interface Version` est le numéro de version d'un programme qui tourne **en permanence** sur la carte, dès qu'elle est alimentée. C'est lui qui fabrique le disque, qui reçoit les fichiers que tu déposes, et qui allume ou éteint le vrai processeur.

Ce programme n'est pas celui que tu écriras. Il est déjà là, tu ne le remplaces pas, et c'est lui qui installera le tien.

## Le disque n'est pas un disque

Regarde les propriétés du disque de la carte dans l'explorateur Windows : clic droit, `Propriétés`.

!!! question "Prédis, puis vérifie"
    Écris tes réponses sur ton cahier **avant** de regarder :

    1. Quelle taille annonce ce disque, d'après toi ?
    2. Copie dessus un fichier texte quelconque, tout petit. Que devient l'espace libre ?

    **Ne fais rien sur la machine tant que tu n'as pas écrit ta réponse.**

??? warning "Correction : le disque ment"
    Le disque annonce **64 Mo**, et il annonce **64 Mo libres**, même quand il contient déjà des fichiers. L'espace libre ne diminue **jamais**.

    Or le processeur de la carte ne porte que **256 ko** de mémoire, soit 256 fois moins que ce que le disque annonce. Il n'y a donc aucun disque de 64 Mo : ce que tu vois est une **boîte aux lettres** que le programme permanent de la carte relève. Il regarde ce qu'on y dépose, et si c'est un programme, il l'installe.

    Le fichier texte que tu as copié n'a servi à rien et disparaîtra au prochain branchement. C'est normal.

## Identifier le lecteur, et ne pas le deviner

C'est Windows qui attribue la lettre du lecteur, et elle change d'un poste à l'autre, parfois d'un branchement à l'autre. Dès la séance suivante, tu devras la donner à la commande qui installe un programme. Il faut donc savoir la **trouver**, et pas la supposer.

Ce qui ne change pas, c'est le **nom** du volume : `MICROBIT`. C'est lui qui identifie la carte, et c'est par lui qu'on retrouve la lettre.

!!! question "Trouve la lettre du lecteur"
    Dans le terminal, écris sur ton cahier ce que tu attends, puis lance :

    ```
    Get-Volume
    ```

    Relève :

    1. la lettre du lecteur dont le nom est `MICROBIT`
    2. le nom du lecteur `C`
    3. la colonne `FileSystem` pour ces deux lecteurs

    **Ne fais rien sur la machine tant que tu n'as pas écrit ta réponse.**

??? warning "Correction : deux lecteurs, deux systèmes de fichiers"
    La carte apparaît sous une lettre libre, souvent `D` ou `E`, avec le nom `MICROBIT`. Le lecteur `C` s'appelle `Windows`.

    La colonne `FileSystem` donne `FAT` pour la carte et `NTFS` pour le disque de l'ordinateur. `FAT` est un format ancien et très simple, que le minuscule programme permanent de la carte sait fabriquer à lui seul.

!!! info "La règle, et elle vaut au-delà de cette carte"
    On identifie un appareil par son **nom**, jamais par son adresse. L'adresse se retrouve à partir du nom, au moment où on en a besoin.

    Prends l'habitude de relancer `Get-Volume` à chaque début de séance, avant de flasher. Écrire dans le mauvais lecteur n'installe rien et ne dit pas toujours pourquoi.

## Ce que tu dois savoir refaire

- Brancher la carte et dire quel modèle c'est, en lisant `DETAILS.TXT`.
- Expliquer pourquoi l'espace libre du disque ne diminue pas.
- Dire ce que fait le programme permanent de la carte, et en quoi il diffère du programme que tu vas écrire.
- **Trouver la lettre du lecteur de la carte en ligne de commande**, à partir de son nom.
