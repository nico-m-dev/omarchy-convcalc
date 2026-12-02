// Keyboard helper for the Unit Converter plugin.
//
// Qt on Wayland reads the system NumLock state only on toggle, not at
// startup (QTBUG-32687). So after a fresh shell start, the numpad keys
// arrive as their NumLock-off alternatives (numpad 4 becomes Key_Left,
// 2 becomes Key_Down, 7 becomes Key_Home, ...) even though NumLock is on.
// This is an environment-wide Qt bug, not a keyboard quirk: any numpad
// reports the same HID usages and keycodes, so the fix below works for
// any user. It also affects Omarchy's own lock screen/launcher/polkit
// fields for the same reason.
//
// We detect those keys *and* verify the event really came from the
// physical numpad via its native scan code (matched against both the
// evdev and xkb = evdev+8 conventions), then re-insert the intended
// digit. The scan-code gate also keeps keyboards without a numpad safe:
// on layouts that emulate a keypad over the letters (e.g. hid-apple)
// the keys keep their letter scan codes, so nothing gets remapped.
// Real cursor/navigation keys keep their normal behaviour because their
// scan codes don't match.
//
// Numpad 5 with NumLock off has no alternate function; some toolkit
// builds report it as Key_Clear, others as Key_unknown. Both variants
// are matched, using its scan code (76 evdev / 84 xkb).
//
// The fields are read-only to Qt (NumericField.qml): QQuickTextInput still
// connects to QClipboard::dataChanged, but q_canPasteChanged() returns before
// reading the offer while the input is read-only. This file therefore also
// computes the replacement text for digits, deletion and selection.

function keyToDigit(key) {
  switch (key) {
    case Qt.Key_Insert: return "0"
    case Qt.Key_End: return "1"
    case Qt.Key_Down: return "2"
    case Qt.Key_PageDown: return "3"
    case Qt.Key_Left: return "4"
    case Qt.Key_Right: return "6"
    case Qt.Key_Home: return "7"
    case Qt.Key_Up: return "8"
    case Qt.Key_PageUp: return "9"
    case Qt.Key_Delete: return "."
    case Qt.Key_Clear: return "5"
    case Qt.Key_Minus: return "-"
    default: return ""
  }
}

// Scan codes (native, both evdev and xkb = evdev+8) that represent each digit.
function scanCodeIsDigit(code, digit) {
  var sets = {
    "0": [82, 90],
    "1": [79, 87],
    "2": [80, 88],
    "3": [81, 89],
    "4": [75, 83],
    "5": [76, 84],
    "6": [77, 85],
    "7": [71, 79],
    "8": [72, 80],
    "9": [73, 81],
    ".": [83, 91],
    "-": [74, 82]
  }
  var list = sets[digit]
  return list !== undefined && list.indexOf(code) !== -1
}

// Digit for keys that Qt can only report as Key_unknown (numpad 5 with
// NumLock effectively off, and its no-op variant 0).
function numpadDigitFromScan(code) {
  if (code === 76 || code === 84) return "5"
  return ""
}

// The character a key event would insert, or "" when it is not a numeric
// character. Numpad keys with NumLock off arrive as navigation keys, so the
// scan-code gate comes first; ordinary keys use their text so layout-specific
// decimal separators keep working.
function numericChar(event) {
  var d = keyToDigit(event.key)
  if (d !== "" && scanCodeIsDigit(event.nativeScanCode, d)) return d
  if (event.key === Qt.Key_unknown) {
    d = numpadDigitFromScan(event.nativeScanCode)
    if (d !== "") return d
  }
  var text = String(event.text || "")
  if (text.length === 1 && "0123456789.,+-eE".indexOf(text) !== -1) return text
  return ""
}

// Apply one key to the field's text without touching the native editor.
// Returns { text, caret } for a handled edit, or null when the key should keep
// its native behaviour (navigation, selection, copy, Tab, Enter, modifiers).
function numericEdit(event, field) {
  if (event.modifiers & Qt.AltModifier || event.modifiers & Qt.MetaModifier)
    return null

  // A read-only TextInput already refuses paste, but consume the shortcuts
  // explicitly so no native clipboard action is attempted.
  if (event.modifiers & Qt.ControlModifier) {
    if (event.key === Qt.Key_V || (event.modifiers & Qt.ShiftModifier && event.key === Qt.Key_Insert)) {
      event.accepted = true
      return null
    }
    return null
  }
  if (event.modifiers & Qt.ShiftModifier && event.key === Qt.Key_Insert) {
    event.accepted = true
    return null
  }

  var text = String(field.text || "")
  var start = Math.min(field.selectionStart, field.selectionEnd)
  var end = Math.max(field.selectionStart, field.selectionEnd)
  if (start < 0 || end < 0) {
    start = end = field.cursorPosition
  }

  var ch = numericChar(event)
  if (ch !== "") return editRange(text, start, end, ch, field.maxLength)

  if (event.key === Qt.Key_Backspace) {
    if (start === end) {
      if (start === 0) return null
      start -= 1
    }
    return editRange(text, start, end, "", field.maxLength)
  }

  if (event.key === Qt.Key_Delete) {
    if (start === end) {
      if (end >= text.length) return null
      end += 1
    }
    return editRange(text, start, end, "", field.maxLength)
  }

  return null
}

// Replace a selection with `ch` and return the new text and caret. The input
// stays a decimal number as parseValue() reads it: optional leading sign,
// digits, at most one decimal separator (dot or comma), and an optional
// exponent. The exponent matters because formatValue() emits it for very
// large or very small results.
function editRange(text, start, end, ch, maxLength) {
  var cap = maxLength > 0 ? maxLength : 32
  if (text.length - (end - start) + ch.length > cap) return null
  var next = text.substring(0, start) + ch + text.substring(end)
  if (!/^[-+]?[0-9]*[.,]?[0-9]*(?:[eE][-+]?[0-9]*)?$/.test(next)) return null
  return { text: next, caret: start + ch.length }
}