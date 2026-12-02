import QtQuick
import qs.Ui
import "keys.js" as KeyFix

// Numeric input that is always read-only to Qt.
//
// Qt 6.12's QQuickTextInput connects to QClipboard::dataChanged, and its
// q_canPasteChanged() reads the complete clipboard offer synchronously unless
// the input is read-only; on Wayland that read has no total byte limit or
// deadline (QTBUG-149610). The read-only guard is the security boundary here:
// keep readOnly true for the field's whole life and do not bind it to focus,
// because setReadOnly() itself probes the clipboard when it clears the flag.
// This field therefore keeps the model value on screen and applies
// physical-key edits itself; navigation, selection and copy stay native.
// Paste is deliberately not offered: this field avoids the unbounded
// clipboard read entirely.
TextField {
  id: root

  property var ctl: null
  property int maxLength: 32
  signal edited(string text)

  readOnly: true
  activeFocusOnPress: true
  cursorVisible: root.activeFocus
  maximumLength: maxLength
  inputMethodHints: Qt.ImhFormattedNumbersOnly

  Keys.onPressed: function(event) {
    if (event.key === Qt.Key_Escape) {
      if (root.ctl) root.ctl.close()
      event.accepted = true
      return
    }

    var edit = KeyFix.numericEdit(event, root)
    if (edit === null) return

    root.edited(edit.text)
    Qt.callLater(function() {
      root.cursorPosition = Math.min(edit.caret, root.text.length)
    })
    event.accepted = true
  }
}
