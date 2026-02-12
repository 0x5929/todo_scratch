import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtCore
import Quickshell

ShellRoot {
    Component.onCompleted: {
        Qt.application.organizationName = "quickshell"
        Qt.application.organizationDomain = "local"
        Qt.application.name = "todo_scratchpad"
    }

    Variants {
        model: Quickshell.screens

        PanelWindow {
            id: win
            property var modelData
            screen: modelData

            // ---- panel geometry ----
            // Quickshell PanelWindow anchoring: pin to left, then set size/position.
            anchors {
                left: true
                top: true
            }
            margins {
                left: 0
                top: Math.round((screen.height - height) / 2)
            }
            // fixed size
            width: 600
            height: Math.min(760, screen.height * 0.8)


            exclusiveZone: 0          // don't reserve tiling space
            focusable: true
            visible: true

            // ---- persistence ----
            Settings {
                id: settings
                category: "todo_scratchpad"
            }

            ListModel { id: todoModel }

            function saveModel() {
                const arr = []
                for (let i = 0; i < todoModel.count; i++) {
                    const it = todoModel.get(i)
                    arr.push({ text: it.text, done: it.done })
                }
                settings.setValue("items", JSON.stringify(arr))
                settings.sync()
            }

            function loadModel() {
                todoModel.clear()
                const raw = settings.value("items", "[]")
                let arr = []
                try { arr = JSON.parse(raw) } catch (e) { arr = [] }
                for (let i = 0; i < arr.length; i++) {
                    const it = arr[i] || {}
                    const t = (it.text ?? "").toString().trim()
                    if (!t.length) continue
                    todoModel.append({ text: t, done: !!it.done })
                }
            }

            Component.onCompleted: loadModel()

            // ---- content root (for Keys) ----
            Item {
                anchors.fill: parent
                focus: true

                // (Optional) quick close key while you iterate
                Keys.onPressed: (ev) => {
                    if (ev.key === Qt.Key_Escape) { win.visible = false; ev.accepted = true; return }
                }

                Rectangle {
                    anchors.fill: parent
                    radius: 16
                    color: "#141414"
                    border.color: "#2a2a2a"
                }

                ColumnLayout {
                    anchors.fill: parent
                    anchors.margins: 14
                    spacing: 10

                    // Header
                    RowLayout {
                        Layout.fillWidth: true
                        Label {
                            text: "Todo"
                            color: "white"
                            font.pixelSize: 20
                            font.weight: 600
                            Layout.fillWidth: true
                        }
                        Button {
                            text: "Hide"
                            onClicked: win.visible = false
                        }
                    }

                    // Input row
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 8

                        TextField {
                            id: input
                            Layout.fillWidth: true
                            placeholderText: "Add item… (Ctrl+Enter)"
                            selectByMouse: true

                            Keys.onPressed: (ev) => {
                                const isEnter = (ev.key === Qt.Key_Return || ev.key === Qt.Key_Enter)
                                if (isEnter && (ev.modifiers & Qt.ControlModifier)) {
                                    addItem()
                                    ev.accepted = true
                                }
                            }
                        }

                        Button { text: "Add"; onClicked: addItem() }
                    }

                    function addItem() {
                        const t = input.text.trim()
                        if (!t.length) return
                        todoModel.append({ text: t, done: false })
                        input.text = ""
                        win.saveModel()
                        input.forceActiveFocus()
                    }

                    // List
                    ListView {
                        id: list
                        Layout.fillWidth: true
                        Layout.fillHeight: true
                        clip: true
                        spacing: 8
                        model: todoModel

                        delegate: Item {
                            id: row
                            width: list.width
                            height: 52
                            property bool dragging: false
                            property int dragIndex: index

                            Rectangle {
                                anchors.fill: parent
                                radius: 12
                                color: row.dragging ? "#232323" : "#1b1b1b"
                                border.color: row.dragging ? "#3a3a3a" : "#2a2a2a"
                            }

                            DropArea {
                                anchors.fill: parent
                                onEntered: (drag) => {
                                    const src = drag.source
                                    if (!src) return
                                    const from = src.dragIndex
                                    const to = index
                                    if (from === to) return
                                    todoModel.move(from, to, 1)
                                    src.dragIndex = to
                                    win.saveModel()
                                }
                            }

                            RowLayout {
                                anchors.fill: parent
                                anchors.margins: 10
                                spacing: 10

                                // Drag handle
                                Rectangle {
                                    width: 22; height: 22; radius: 6
                                    color: "#2a2a2a"; border.color: "#3a3a3a"
                                    Layout.alignment: Qt.AlignVCenter

                                    Text { anchors.centerIn: parent; text: "⋮⋮"; color: "#cfcfcf"; font.pixelSize: 14 }

                                    MouseArea {
                                        anchors.fill: parent
                                        cursorShape: Qt.OpenHandCursor
                                        drag.target: dragProxy
                                        drag.axis: Drag.YAxis

                                        onPressed: cursorShape = Qt.ClosedHandCursor
                                        onReleased: {
                                            cursorShape = Qt.OpenHandCursor
                                            row.dragging = false
                                            row.Drag.active = false
                                            win.saveModel()
                                        }
                                        onPositionChanged: {
                                            if (drag.active) {
                                                row.dragging = true
                                                row.dragIndex = index
                                                row.Drag.active = true
                                            }
                                        }
                                    }
                                }

                                CheckBox {
                                    checked: model.done
                                    onToggled: { todoModel.setProperty(index, "done", checked); win.saveModel() }
                                    Layout.alignment: Qt.AlignVCenter
                                }

                                Label {
                                    Layout.fillWidth: true
                                    text: model.text
                                    color: "white"
                                    elide: Label.ElideRight
                                    font.pixelSize: 15
                                    font.strikeout: model.done
                                    opacity: model.done ? 0.55 : 1.0
                                    Layout.alignment: Qt.AlignVCenter
                                }

                                Button {
                                    text: "↑"; enabled: index > 0
                                    onClicked: { todoModel.move(index, index - 1, 1); win.saveModel() }
                                }
                                Button {
                                    text: "↓"; enabled: index < todoModel.count - 1
                                    onClicked: { todoModel.move(index, index + 1, 1); win.saveModel() }
                                }
                                Button {
                                    text: "Del"
                                    onClicked: { todoModel.remove(index); win.saveModel() }
                                }
                            }

                            Item { id: dragProxy; anchors.fill: parent; visible: false }

                            Drag.source: row
                            Drag.hotSpot.x: width / 2
                            Drag.hotSpot.y: height / 2
                        }
                    }

                    // Footer
                    RowLayout {
                        Layout.fillWidth: true
                        spacing: 10

                        Button {
                            text: "Clear done"
                            onClicked: {
                                for (let i = todoModel.count - 1; i >= 0; i--) {
                                    if (todoModel.get(i).done) todoModel.remove(i)
                                }
                                win.saveModel()
                            }
                        }

                        Button { text: "Clear all"; onClicked: { todoModel.clear(); win.saveModel() } }

                        Item { Layout.fillWidth: true }
                        Label { text: todoModel.count + " items"; color: "#aaaaaa" }
                    }
                }
            }
        }
    }
}

