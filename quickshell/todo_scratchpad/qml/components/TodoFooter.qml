import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

RowLayout {
  required property int count

  signal clearDone()
  signal clearAll()

  Button { text: "Clear done"; onClicked: clearDone() }
  Button { text: "Clear all"; onClicked: clearAll() }

  Item { Layout.fillWidth: true }
  Label { text: count + " items"; color: "#aaaaaa" }
}

