import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

RowLayout {
  id: root
  signal addRequested(string text)

  function focusInput() { input.forceActiveFocus() }

  TextField {
    id: input
    Layout.fillWidth: true
    placeholderText: "Add item… (Ctrl+Enter)"
    selectByMouse: true

    Keys.onPressed: (ev) => {
      const isEnter = (ev.key === Qt.Key_Return || ev.key === Qt.Key_Enter)
      if (isEnter && (ev.modifiers & Qt.ControlModifier)) {
        const t = input.text.trim()
        if (t.length) root.addRequested(t)
        input.text = ""
        ev.accepted = true
      }
    }
  }

  Button {
    text: "Add"
    onClicked: {
      const t = input.text.trim()
      if (!t.length) return
      root.addRequested(t)
      input.text = ""
      input.forceActiveFocus()
    }
  }
}

