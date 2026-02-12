import QtQuick
import QtQuick.Controls
import QtQuick.Layouts
import QtCore
import Quickshell

import "../../js/store/TodoStore.js" as TodoStore
import "../../js/util/SettingsUtil.js" as SettingsUtil


PanelWindow {
  id: win
  property var screen
  property var controller

  // fixed geometry (your desired size)
  implicitHeight: 600
  implicitWidth: 600

  anchors {
    left: true
    top: true
  }

  margins {
    left: 0
    top: (screen ? Math.round((screen.height - implicitHeight) / 2) : 0)
  }

  exclusiveZone: 0
  focusable: true
  visible: false

  Loader {
    id: settingsLoader
    active: false
    sourceComponent: Settings {
      id: settings
      category: "todo_scratchpad"
    }
  }


  ListModel { id: todoModel }

  function persist() {
    SettingsUtil.writeJson(settings, "items", TodoStore.toArray(todoModel))
  }

  Component.onCompleted: {
    settingsLoader.active = true

    const settings = settingsLoader.item
    const arr = SettingsUtil.readJson(settings, "items", [])
    TodoStore.loadFromArray(todoModel, arr)
    inputRow.focusInput()

    if (controller && controller.registerPanel) {
      controller.registerPanel(win)
    }
  }

  Item {
    anchors.fill: parent
    focus: true

    Keys.onPressed: (ev) => {
      if (ev.key === Qt.Key_Escape) { win.visible = false; ev.accepted = true; return; }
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

      TodoHeader {
        Layout.fillWidth: true
        onHideRequested: win.visible = false
      }

      TodoInput {
        id: inputRow
        Layout.fillWidth: true

        onAddRequested: (text) => {
          if (TodoStore.add(todoModel, text)) persist()
        }
      }

      TodoList {
        Layout.fillWidth: true
        Layout.fillHeight: true

        todoModel: todoModel

        onToggleDone: (index, done) => {
          if (TodoStore.setDone(todoModel, index, done)) persist()
        }
        onDeleteItem: (index) => {
          if (TodoStore.remove(todoModel, index)) persist()
        }
        onMoveItem: (from, to) => {
          if (TodoStore.move(todoModel, from, to)) persist()
        }
      }

      TodoFooter {
        Layout.fillWidth: true
        count: todoModel.count

        onClearDone: () => {
          if (TodoStore.clearDone(todoModel)) persist()
        }
        onClearAll: () => {
          if (TodoStore.clearAll(todoModel)) persist()
        }
      }
    }
  }
}

