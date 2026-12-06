import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

ApplicationWindow {
    id: fenetre
    visible: true
    width: 440
    height: 760
    minimumWidth: 400
    minimumHeight: 600
    title: "Mastermind"
    color: "#141c26"

    // ------------------------------------------------------------------
    // Réglages de la partie. Le Python les LIT, il ne les modifie pas.
    // ------------------------------------------------------------------
    property int taille: 4                // longueur de la combinaison
    property string couleurs: "RVBJOM"    // lettres des couleurs jouables
    property int essais: 10               // nombre de lignes du plateau

    // Proposition en cours de saisie. Les clics sur la palette la
    // construisent, le Python la lit au moment où on valide.
    property string proposition: ""

    // Couleur d'affichage d'une lettre. Une lettre inconnue, ou la chaîne
    // vide, donne un emplacement vide.
    function couleurDe(lettre) {
        if (lettre === "R") return "#e94f48"    // Rouge
        if (lettre === "V") return "#39b86b"    // Vert
        if (lettre === "B") return "#3b8ede"    // Bleu
        if (lettre === "J") return "#f2c230"    // Jaune
        if (lettre === "O") return "#ef8c32"    // Orange
        if (lettre === "M") return "#9b59d0"    // Mauve
        return "#26313f"                        // emplacement vide
    }

    // ------------------------------------------------------------------
    // Composants réutilisables
    // ------------------------------------------------------------------

    // Un seul pion coloré.
    component Pion: Rectangle {
        property string lettre: ""
        property int diametre: 26
        width: diametre
        height: diametre
        radius: diametre / 2
        color: fenetre.couleurDe(lettre)
        border.width: 1
        border.color: lettre === "" ? "#3a475a" : "#55000000"
    }

    // Une rangée de `taille` pions, décrite par une chaîne comme "RVBJ".
    component Rangee: Row {
        id: rangee
        property string combinaison: ""
        property int diametre: 26
        spacing: 8
        Repeater {
            model: fenetre.taille
            delegate: Pion {
                lettre: rangee.combinaison.charAt(index)
                diametre: rangee.diametre
            }
        }
    }

    // Le verdict d'un essai : pion plein = bien placé, pion creux = présent
    // mais mal placé, pion sombre = rien.
    component Verdict: Grid {
        id: verdict
        property int bienPlaces: 0
        property int malPlaces: 0
        columns: 2
        spacing: 5
        Repeater {
            model: fenetre.taille
            delegate: Rectangle {
                width: 12
                height: 12
                radius: 6
                color: index < verdict.bienPlaces ? "#ffffff" : "transparent"
                border.width: 1
                border.color: index < verdict.bienPlaces + verdict.malPlaces
                              ? "#ffffff" : "#3a475a"
            }
        }
    }

    // Une ligne du plateau : la proposition jouée, puis son verdict.
    component LigneEssai: Rectangle {
        id: ligne
        property string proposition: ""
        property int bienPlaces: 0
        property int malPlaces: 0
        property bool active: false

        Layout.fillWidth: true
        Layout.fillHeight: true
        Layout.minimumHeight: 30
        implicitHeight: 38
        radius: 10
        color: ligne.active ? "#20ffffff" : "#0affffff"
        border.width: 1
        border.color: ligne.active ? "#6f8aa8" : "transparent"

        RowLayout {
            anchors.fill: parent
            anchors.leftMargin: 12
            anchors.rightMargin: 12
            Rangee {
                combinaison: ligne.proposition
                diametre: Math.min(26, ligne.height - 12)
            }
            Item { Layout.fillWidth: true }
            Verdict {
                bienPlaces: ligne.bienPlaces
                malPlaces: ligne.malPlaces
            }
        }
    }

    // Un bouton dont l'apparence ne dépend pas du système.
    component BoutonPlat: Button {
        id: bouton
        property color fond: "#3b8ede"
        implicitHeight: 38
        font.pixelSize: 15
        font.bold: true
        contentItem: Label {
            text: bouton.text
            font: bouton.font
            color: bouton.enabled ? "#ffffff" : "#6a7686"
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
        }
        background: Rectangle {
            radius: 9
            color: !bouton.enabled ? "#2a3545"
                 : bouton.down ? Qt.darker(bouton.fond, 1.35)
                 : bouton.fond
        }
    }

    // ------------------------------------------------------------------
    // L'interface
    // ------------------------------------------------------------------

    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#223049" }
            GradientStop { position: 1.0; color: "#121a24" }
        }
    }

    ColumnLayout {
        anchors.fill: parent
        anchors.margins: 16
        spacing: 10

        // ---- En-tête -------------------------------------------------
        RowLayout {
            Layout.fillWidth: true
            Label {
                text: "Mastermind"
                color: "#ffffff"
                font.pixelSize: 26
                font.bold: true
            }
            Item { Layout.fillWidth: true }
            BoutonPlat {
                objectName: "btn_nouvelle"
                text: "Nouvelle partie"
                fond: "#44536a"
                font.pixelSize: 13
                implicitWidth: 130
                implicitHeight: 32
            }
        }

        // ---- La combinaison à deviner --------------------------------
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: 56
            radius: 12
            color: "#12ffffff"

            RowLayout {
                anchors.fill: parent
                anchors.leftMargin: 14
                anchors.rightMargin: 14
                Label {
                    text: "Combinaison"
                    color: "#9db0c9"
                    font.pixelSize: 14
                }
                Item { Layout.fillWidth: true }
                Row {
                    id: secret
                    objectName: "secret"
                    property string combinaison: ""
                    property bool cachee: true
                    spacing: 8
                    Repeater {
                        model: fenetre.taille
                        delegate: Rectangle {
                            width: 28
                            height: 28
                            radius: 14
                            color: secret.cachee
                                   ? "#2b3747"
                                   : fenetre.couleurDe(secret.combinaison.charAt(index))
                            border.width: 1
                            border.color: "#55000000"
                            Label {
                                anchors.centerIn: parent
                                visible: secret.cachee
                                text: "?"
                                color: "#7e8ea3"
                                font.pixelSize: 15
                                font.bold: true
                            }
                        }
                    }
                }
            }
        }

        // ---- Le plateau : un essai par ligne -------------------------
        // Il y a exactement `essais` lignes. Si tu changes ce nombre,
        // ajoute ou retire des LigneEssai ici.
        ColumnLayout {
            Layout.fillWidth: true
            Layout.fillHeight: true
            spacing: 5
            LigneEssai { objectName: "ligne0" }
            LigneEssai { objectName: "ligne1" }
            LigneEssai { objectName: "ligne2" }
            LigneEssai { objectName: "ligne3" }
            LigneEssai { objectName: "ligne4" }
            LigneEssai { objectName: "ligne5" }
            LigneEssai { objectName: "ligne6" }
            LigneEssai { objectName: "ligne7" }
            LigneEssai { objectName: "ligne8" }
            LigneEssai { objectName: "ligne9" }
        }

        // ---- Légende du verdict --------------------------------------
        RowLayout {
            Layout.fillWidth: true
            spacing: 7
            Rectangle { width: 11; height: 11; radius: 6; color: "#ffffff" }
            Label { text: "bien placé"; color: "#9db0c9"; font.pixelSize: 12 }
            Item { width: 8 }
            Rectangle {
                width: 11; height: 11; radius: 6
                color: "transparent"
                border.width: 1
                border.color: "#ffffff"
            }
            Label { text: "présent, mal placé"; color: "#9db0c9"; font.pixelSize: 12 }
            Item { Layout.fillWidth: true }
        }

        // ---- La saisie -----------------------------------------------
        Rectangle {
            Layout.fillWidth: true
            implicitHeight: saisie.implicitHeight + 28
            radius: 12
            color: "#12ffffff"

            ColumnLayout {
                id: saisie
                anchors.fill: parent
                anchors.margins: 14
                spacing: 12

                RowLayout {
                    Layout.fillWidth: true
                    Label {
                        text: "Ta proposition"
                        color: "#9db0c9"
                        font.pixelSize: 14
                    }
                    Item { Layout.fillWidth: true }
                    Rangee { combinaison: fenetre.proposition; diametre: 28 }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10
                    Repeater {
                        model: fenetre.couleurs.length
                        delegate: Rectangle {
                            width: 38
                            height: 38
                            radius: 19
                            color: fenetre.couleurDe(fenetre.couleurs.charAt(index))
                            border.width: zone.containsMouse ? 2 : 1
                            border.color: zone.containsMouse ? "#ffffff" : "#55000000"
                            Label {
                                anchors.centerIn: parent
                                text: fenetre.couleurs.charAt(index)
                                color: "#99000000"
                                font.pixelSize: 16
                                font.bold: true
                            }
                            MouseArea {
                                id: zone
                                anchors.fill: parent
                                hoverEnabled: true
                                onClicked: {
                                    if (fenetre.proposition.length < fenetre.taille) {
                                        fenetre.proposition += fenetre.couleurs.charAt(index)
                                    }
                                }
                            }
                        }
                    }
                    Item { Layout.fillWidth: true }
                }

                RowLayout {
                    Layout.fillWidth: true
                    spacing: 10
                    BoutonPlat {
                        objectName: "btn_valider"
                        text: "Valider"
                        Layout.fillWidth: true
                        enabled: fenetre.proposition.length === fenetre.taille
                    }
                    BoutonPlat {
                        objectName: "btn_effacer"
                        text: "Effacer"
                        fond: "#44536a"
                        implicitWidth: 110
                        enabled: fenetre.proposition.length > 0
                        onClicked: {
                            fenetre.proposition = fenetre.proposition.substring(
                                0, fenetre.proposition.length - 1)
                        }
                    }
                }
            }
        }

        // ---- Le message de la partie ---------------------------------
        Label {
            objectName: "message"
            Layout.fillWidth: true
            text: ""
            color: "#ffffff"
            font.pixelSize: 15
            horizontalAlignment: Text.AlignHCenter
        }
    }
}
