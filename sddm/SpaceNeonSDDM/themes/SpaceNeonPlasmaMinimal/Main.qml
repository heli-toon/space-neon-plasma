/*
 * Space Neon Plasma Minimal — SDDM greeter
 * Pure Qt Quick: no Plasma/Kirigami runtime dependencies.
 */

import QtQuick 2.15
import QtQuick.Controls 2.15
import QtQuick.VirtualKeyboard 2.4

Rectangle {
    id: root

    width: 1920
    height: 1080
    color: "#0A0A0B"
    focus: true

    // Design contract: deep-space black, one neon accent, grayscale everything else.
    readonly property color accent: "#FF6B00"
    readonly property color foreground: "#F0F0F0"
    readonly property color muted: "#8A8A90"
    readonly property color surface: "#141416"
    readonly property color borderIdle: "#2A2A2E"
    readonly property string monoFamily: "JetBrainsMono Nerd Font Mono"

    property date now: new Date()
    property int selectedUserIndex: userModel.lastIndex >= 0 ? userModel.lastIndex : 0
    property string selectedUsername: userModel.lastUser ? userModel.lastUser : ""
    property string selectedRealName: ""
    property string errorMessage: ""
    property int sessionIndex: sessionModel.lastIndex >= 0 ? sessionModel.lastIndex : 0
    property string sessionName: ""
    property bool hasSessions: false
    property bool sessionListOpen: false
    property bool keyboardRequested: false

    readonly property real keyboardHeight: inputPanel.visible ? inputPanel.height : 0
    readonly property bool keyboardOpen: inputPanel.visible && inputPanel.height > 0

    function applyUser(name, realName) {
        selectedUsername = name || ""
        selectedRealName = realName || name || ""
    }

    function submitLogin() {
        var user = userModel.count > 0
            ? root.selectedUsername
            : usernameInput.text.replace(/^\s+|\s+$/g, "")

        if (!user || passwordInput.text.length === 0) {
            root.errorMessage = user ? "Enter your password" : "Enter your username and password"
            if (user)
                passwordInput.forceActiveFocus()
            else
                usernameInput.forceActiveFocus()
            return
        }

        root.errorMessage = ""
        root.sessionListOpen = false
        sddm.login(user, passwordInput.text, root.sessionIndex)
    }

    Connections {
        target: sddm

        function onLoginFailed() {
            root.errorMessage = "Authentication failed"
            passwordInput.selectAll()
            passwordInput.forceActiveFocus()
        }

        function onLoginSucceeded() {
            passwordInput.text = ""
            root.errorMessage = ""
        }
    }

    Timer {
        interval: 1000
        running: true
        repeat: true
        onTriggered: root.now = new Date()
    }

    Component.onCompleted: {
        if (userModel.count === 0)
            usernameInput.forceActiveFocus()
        else
            passwordInput.forceActiveFocus()
    }

    // Background image — path comes from theme.conf (relative to this theme folder).
    Image {
        id: backgroundImage
        anchors.fill: parent
        source: Qt.resolvedUrl(config.background && config.background.length > 0
                               ? config.background
                               : "background.jpg")
        fillMode: Image.PreserveAspectCrop
        asynchronous: false
        cache: true
        sourceSize.width: root.width
        sourceSize.height: root.height

        onStatusChanged: {
            if (status === Image.Error && source !== Qt.resolvedUrl("background.jpg"))
                source = Qt.resolvedUrl("background.jpg")
        }
    }

    // Keep text readable over any background without hiding the artwork completely.
    Rectangle {
        anchors.fill: parent
        gradient: Gradient {
            GradientStop { position: 0.0; color: "#990A0A0B" }
            GradientStop { position: 0.45; color: "#550A0A0B" }
            GradientStop { position: 1.0; color: "#E60A0A0B" }
        }
    }

    // Clicking the empty background restores keyboard focus to the password field.
    MouseArea {
        anchors.fill: parent
        onClicked: {
            root.sessionListOpen = false
            if (userModel.count === 0 && usernameInput.text.length === 0)
                usernameInput.forceActiveFocus()
            else
                passwordInput.forceActiveFocus()
        }
    }

    // Brand mark
    Text {
        anchors.top: parent.top
        anchors.left: parent.left
        anchors.margins: 32
        z: 2

        text: "SPACE NEON  /  PLASMA MINIMAL"
        color: root.muted
        font.family: root.monoFamily
        font.pixelSize: 12
        font.letterSpacing: 3
    }

    // Hidden helpers keep the displayed session name in sync with sessionModel.
    Repeater {
        model: sessionModel

        delegate: Item {
            visible: false

            Component.onCompleted: {
                root.hasSessions = true
                if (index === root.sessionIndex)
                    root.sessionName = model.name
            }
        }
    }

    // Session picker (top right)
    Item {
        id: sessionPicker
        anchors.top: parent.top
        anchors.right: parent.right
        anchors.margins: 24
        z: 6
        visible: root.hasSessions
        width: sessionButton.width
        height: sessionButton.height

        Rectangle {
            id: sessionButton
            width: sessionButtonLabel.implicitWidth + 24
            height: 30

            color: root.sessionListOpen ? "#1F140B" : "transparent"
            border.width: 1
            border.color: root.sessionListOpen || sessionButtonMouse.containsMouse
                          ? root.accent : root.borderIdle

            Text {
                id: sessionButtonLabel
                anchors.centerIn: parent
                text: (root.sessionName || "Session").toUpperCase()
                color: root.sessionListOpen || sessionButtonMouse.containsMouse
                       ? root.foreground : root.muted
                font.family: root.monoFamily
                font.pixelSize: 11
                font.letterSpacing: 1
            }

            MouseArea {
                id: sessionButtonMouse
                anchors.fill: parent
                hoverEnabled: true
                cursorShape: Qt.PointingHandCursor
                onClicked: root.sessionListOpen = !root.sessionListOpen
            }
        }

        Rectangle {
            id: sessionMenu
            visible: root.sessionListOpen
            anchors.top: sessionButton.bottom
            anchors.topMargin: 6
            anchors.right: parent.right
            width: Math.max(sessionButton.width, 220)
            height: sessionColumn.height + 12

            color: root.surface
            border.width: 1
            border.color: root.accent

            Column {
                id: sessionColumn
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.top: parent.top
                anchors.topMargin: 6
                spacing: 2

                Repeater {
                    model: sessionModel

                    delegate: Rectangle {
                        width: sessionColumn.width
                        height: 30
                        color: sessionItemMouse.containsMouse
                               ? (index === root.sessionIndex ? "#2A1A0C" : "#1F140B")
                               : "transparent"

                        Text {
                            anchors.left: parent.left
                            anchors.leftMargin: 10
                            anchors.right: parent.right
                            anchors.rightMargin: 10
                            anchors.verticalCenter: parent.verticalCenter

                            text: model.name
                            elide: Text.ElideRight
                            color: index === root.sessionIndex ? root.accent : root.foreground
                            font.family: root.monoFamily
                            font.pixelSize: 12
                        }

                        MouseArea {
                            id: sessionItemMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: {
                                root.sessionIndex = index
                                root.sessionName = model.name
                                root.sessionListOpen = false
                            }
                        }
                    }
                }
            }
        }
    }

    // Center stack: clock, date, user, password.
    Column {
        id: centerColumn
        width: Math.min(parent.width - 64, 460)
        x: (parent.width - width) / 2
        spacing: 18

        y: {
            var available = root.height - root.keyboardHeight
            var offset = root.keyboardOpen ? 0 : -root.height * 0.025
            return Math.max(16, (available - height) / 2 + offset)
        }

        Column {
            id: clockBlock
            visible: !root.keyboardOpen
            width: parent.width
            spacing: 10

            Text {
                anchors.horizontalCenter: parent.horizontalCenter

                text: Qt.formatTime(root.now, "HH:mm")
                color: root.foreground
                font.family: root.monoFamily
                font.pixelSize: Math.max(52, Math.min(root.height * 0.12, 112))
                font.weight: Font.Light
                font.letterSpacing: 2
            }

            Text {
                anchors.horizontalCenter: parent.horizontalCenter

                text: Qt.formatDate(root.now, "dddd, d MMMM yyyy")
                color: root.muted
                font.family: root.monoFamily
                font.pixelSize: 15
                font.letterSpacing: 1
            }

            Rectangle {
                anchors.horizontalCenter: parent.horizontalCenter
                width: 56
                height: 2
                color: root.accent
            }

            Item {
                width: 1
                height: 6
            }
        }

        // User switcher (only useful when the machine has more than one local account).
        Row {
            anchors.horizontalCenter: parent.horizontalCenter
            spacing: 8
            visible: userModel.count > 1

            Repeater {
                model: userModel

                delegate: Rectangle {
                    width: Math.min(userLabel.implicitWidth + 28, 220)
                    height: 34

                    color: index === root.selectedUserIndex ? "#1F140B" : "transparent"
                    border.width: 1
                    border.color: index === root.selectedUserIndex ? root.accent : root.borderIdle

                    Text {
                        id: userLabel
                        anchors.centerIn: parent
                        width: Math.min(implicitWidth, 192)
                        elide: Text.ElideRight
                        text: model.realName || model.name
                        color: index === root.selectedUserIndex ? root.foreground : root.muted
                        font.family: root.monoFamily
                        font.pixelSize: 13
                    }

                    MouseArea {
                        anchors.fill: parent
                        cursorShape: Qt.PointingHandCursor
                        onClicked: {
                            root.selectedUserIndex = index
                            root.applyUser(model.name, model.realName || model.name)
                            root.errorMessage = ""
                            passwordInput.text = ""
                            passwordInput.forceActiveFocus()
                        }
                    }

                    Component.onCompleted: {
                        if (index === root.selectedUserIndex)
                            root.applyUser(model.name, model.realName || model.name)
                    }
                }
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter

            text: root.selectedRealName || root.selectedUsername
                  ? (root.selectedRealName || root.selectedUsername)
                  : "Local account"
            color: root.foreground
            font.family: root.monoFamily
            font.pixelSize: 17
            font.weight: Font.Medium
        }

        // Fallback username prompt when the greeter cannot enumerate users.
        Rectangle {
            width: parent.width
            height: 46
            visible: userModel.count === 0

            color: root.surface
            border.width: 1
            border.color: usernameInput.activeFocus ? root.accent : root.borderIdle

            TextField {
                id: usernameInput
                anchors.fill: parent
                leftPadding: 16
                rightPadding: 16

                color: root.foreground
                placeholderText: "Username"
                placeholderTextColor: root.muted
                font.family: root.monoFamily
                font.pixelSize: 15
                background: Item {}
                selectByMouse: true
                onAccepted: passwordInput.forceActiveFocus()
            }
        }

        // Password row
        Rectangle {
            width: parent.width
            height: 48

            color: root.surface
            border.width: 1
            border.color: passwordInput.activeFocus ? root.accent : root.borderIdle

            TextField {
                id: passwordInput
                anchors.fill: parent
                anchors.rightMargin: 54
                leftPadding: 16
                rightPadding: 8

                color: root.foreground
                placeholderText: "Password"
                placeholderTextColor: root.muted
                echoMode: TextInput.Password
                font.family: root.monoFamily
                font.pixelSize: 15
                background: Item {}
                selectByMouse: true

                onAccepted: root.submitLogin()
                onTextChanged: {
                    if (root.errorMessage.length > 0)
                        root.errorMessage = ""
                }
                Keys.onEscapePressed: text = ""
            }

            Rectangle {
                anchors.right: parent.right
                anchors.rightMargin: 6
                anchors.verticalCenter: parent.verticalCenter
                width: 40
                height: parent.height - 12

                color: submitMouse.containsMouse ? root.accent : "transparent"
                border.width: 1
                border.color: root.accent

                Text {
                    anchors.centerIn: parent
                    text: ">"
                    color: submitMouse.containsMouse ? "#0A0A0B" : root.accent
                    font.family: root.monoFamily
                    font.pixelSize: 18
                    font.weight: Font.Bold
                }

                MouseArea {
                    id: submitMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: root.submitLogin()
                }
            }
        }

        Text {
            anchors.horizontalCenter: parent.horizontalCenter
            height: 18
            visible: root.errorMessage.length > 0

            text: root.errorMessage
            color: root.accent
            font.family: root.monoFamily
            font.pixelSize: 12
        }
    }

    // On-screen keyboard toggle (desktop users never need it; touch users can summon it).
    Rectangle {
        anchors.left: parent.left
        anchors.bottom: parent.bottom
        anchors.margins: 24
        z: 6
        width: keyboardLabel.implicitWidth + 20
        height: 30

        color: root.keyboardRequested ? "#1F140B" : "transparent"
        border.width: 1
        border.color: root.keyboardRequested || keyboardMouse.containsMouse
                      ? root.accent : root.borderIdle

        Text {
            id: keyboardLabel
            anchors.centerIn: parent
            text: "KEYBOARD"
            color: root.keyboardRequested || keyboardMouse.containsMouse
                   ? root.foreground : root.muted
            font.family: root.monoFamily
            font.pixelSize: 11
            font.letterSpacing: 1
        }

        MouseArea {
            id: keyboardMouse
            anchors.fill: parent
            hoverEnabled: true
            cursorShape: Qt.PointingHandCursor
            onClicked: {
                root.keyboardRequested = !root.keyboardRequested
                if (root.keyboardRequested)
                    passwordInput.forceActiveFocus()
            }
        }
    }

    // Power actions
    Row {
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.margins: 24
        spacing: 6
        z: 6

        Repeater {
            model: [
                { label: "SLEEP", action: "suspend", allowed: sddm.canSuspend },
                { label: "RESTART", action: "reboot", allowed: sddm.canReboot },
                { label: "SHUT DOWN", action: "powerOff", allowed: sddm.canPowerOff }
            ]

            delegate: Rectangle {
                width: actionLabel.implicitWidth + 20
                height: 30

                visible: modelData.allowed !== false
                color: actionMouse.containsMouse ? "#1F140B" : "transparent"
                border.width: 1
                border.color: actionMouse.containsMouse ? root.accent : root.borderIdle

                Text {
                    id: actionLabel
                    anchors.centerIn: parent
                    text: modelData.label
                    color: actionMouse.containsMouse ? root.foreground : root.muted
                    font.family: root.monoFamily
                    font.pixelSize: 11
                    font.letterSpacing: 1
                }

                MouseArea {
                    id: actionMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        if (modelData.action === "suspend")
                            sddm.suspend()
                        else if (modelData.action === "reboot")
                            sddm.reboot()
                        else if (modelData.action === "powerOff")
                            sddm.powerOff()
                    }
                }
            }
        }
    }

    // Virtual keyboard is opt-in; otherwise SDDM's default InputMethod would cover the form.
    InputPanel {
        id: inputPanel
        width: parent.width
        active: root.keyboardRequested && Qt.inputMethod.visible
        visible: active
        y: parent.height - height
        z: 10
    }
}
