import QtQuick
import QtCore
import Quickshell
import Quickshell.Io

import "qml/components" as C

ShellRoot {
  id: root

  property var panels: []

  function setAllVisible(v): void {
    console.log("todo_scratchpad: setAllVisible", v, "panels=", panels.length)
    for (let i = 0; i < panels.length; i++) {
      panels[i].visible = v
      if (v) panels[i].requestActivate()
    }
  }

  function toggleAll(): void {
    console.log("todo_scratchpad: toggleAll panels=", panels.length)
    if (panels.length === 0) return
    setAllVisible(!panels[0].visible)
  }

  Component.onCompleted: {
    Qt.application.organizationName = "quickshell-community"
    Qt.application.organizationDomain = "local"
    Qt.application.name = "todo_scratchpad"
  }

  Instantiator {
    id: panelMaker
    model: Quickshell.screens

    delegate: C.TodoPanel {
      screen: modelData
    }

    onObjectAdded: (index, object) => {
      root.panels.push(object)
      console.log("todo_scratchpad: panel added", index, "panels=", root.panels.length)
    }

    onObjectRemoved: (index, object) => {
      const i = root.panels.indexOf(object)
      if (i >= 0) root.panels.splice(i, 1)
      console.log("todo_scratchpad: panel removed", index, "panels=", root.panels.length)
    }
  }

  IpcHandler {
    target: "todo_scratchpad"
    function toggle(): void { root.toggleAll() }
    function open(): void { root.setAllVisible(true) }
    function close(): void { root.setAllVisible(false) }
  }
}

