import QtQuick
import qs.Commons
import qs.Commons as Commons

// Simple label/value row used in the calculator result area. The value is
// right-aligned; long values would clash with the label, so keep labels short.
Row {
  id: row

  property string label: ""
  property string value: ""
  property string fontFamily: Style.font.family
  property color labelColor: Commons.Color.popups.text
  property color valueColor: Commons.Color.accent

  width: parent ? parent.width : 0
  spacing: Style.spacing.md

  Text {
    textFormat: Text.PlainText
    id: labelText
    text: row.label
    font.family: row.fontFamily
    font.pixelSize: Style.font.bodySmall
    color: row.labelColor
  }

  Rectangle {
    color: "transparent"
    width: parent.width - labelText.implicitWidth - valueText.implicitWidth - parent.spacing * 2
    height: 1
  }

  Text {
    textFormat: Text.PlainText
    id: valueText
    text: row.value
    font.family: row.fontFamily
    font.pixelSize: Style.font.bodySmall
    font.bold: true
    color: row.valueColor
    horizontalAlignment: Text.AlignRight
  }
}