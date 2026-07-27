import QtQuick 2.15
import SddmComponents 2.0

Clock {
  id: time
  color: config.FgBase
  timeFont.family: config.Font
  dateFont.family: config.Font
  anchors {
    margins: 8
    top: parent.top
    right: parent.right
  }
}
