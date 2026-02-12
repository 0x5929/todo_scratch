import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

RowLayout {
  signal hideRequested()

  Label {
    text: "Todo"
    color: "white"
    font.pixelSize: 20
    font.weight: 600
    Layout.fillWidth: true
  }

  Button {
    text: "Hide"
    onClicked: hideRequested()
  }
}

