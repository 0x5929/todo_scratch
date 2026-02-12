import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

Item {
  id: row
  height: 52

  required property int index
  required property string text
  required property bool done

  signal toggleDone(int index, bool done)
  signal deleteItem(int index)
  signal moveItem(int from, int to)

  property bool dragging: false
  property int dragIndex: index

  readonly property int totalCount: (ListView.view ? ListView.view.count : 0)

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
      const to = row.index
      if (from === to) return
      row.moveItem(from, to)
      src.dragIndex = to
    }
  }

  RowLayout {
    anchors.fill: parent
    anchors.margins: 10
    spacing: 10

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
        }
        onPositionChanged: {
          if (drag.active) {
            row.dragging = true
            row.dragIndex = row.index
            row.Drag.active = true
          }
        }
      }
    }

    CheckBox {
      id: doneBox
      Layout.alignment: Qt.AlignVCenter
      onToggled: row.toggleDone(row.index, checked)
    }

    // Force checkbox to always reflect the model (prevents “sticky” checked state)
    Binding {
      target: doneBox
      property: "checked"
      value: row.done
    }

    Label {
      Layout.fillWidth: true
      text: row.text
      color: "white"
      elide: Label.ElideRight
      font.pixelSize: 15
      font.strikeout: row.done
      opacity: row.done ? 0.55 : 1.0
      Layout.alignment: Qt.AlignVCenter
    }

    Button {
      text: "↑"
      enabled: row.index > 0
      onClicked: row.moveItem(row.index, row.index - 1)
    }

    Button {
      text: "↓"
      enabled: row.index < (row.totalCount - 1)
      onClicked: row.moveItem(row.index, row.index + 1)
    }

    Button {
      text: "Del"
      onClicked: row.deleteItem(row.index)
    }
  }

  Item { id: dragProxy; anchors.fill: parent; visible: false }

  Drag.source: row
  Drag.hotSpot.x: width / 2
  Drag.hotSpot.y: height / 2
}

