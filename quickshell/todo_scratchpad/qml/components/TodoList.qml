import QtQuick
import QtQuick.Controls

ListView {
  id: list

  required property var todoModel

  signal toggleDone(int index, bool done)
  signal deleteItem(int index)
  signal moveItem(int from, int to)

  clip: true
  spacing: 8
  boundsBehavior: Flickable.StopAtBounds

  model: todoModel

  delegate: Item {
    id: d
    width: list.width
    height: row.height

    // Capture the delegate index in THIS scope (stable)
    readonly property int rowIndex: index

    // Pull the item once, in THIS scope (stable)
    readonly property var obj: list.model.get(rowIndex)

    TodoRow {
      id: row
      anchors.fill: parent

      // Pass stable, per-row values
      index: d.rowIndex
      text: String(d.obj && d.obj.text !== undefined ? d.obj.text : "")
      done: !!(d.obj && d.obj.done)

      onToggleDone: (i, isDone) => list.toggleDone(i, isDone)
      onDeleteItem: (i) => list.deleteItem(i)
      onMoveItem: (from, to) => list.moveItem(from, to)
    }
  }
}

