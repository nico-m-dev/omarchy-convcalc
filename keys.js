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

// Insert a digit exactly like a normal keystroke: any selection is replaced
// and the caret moves past the inserted character.
function insertDigit(field, d) {
  var s = field.selectionStart
  var e = field.selectionEnd
  if (e > s) field.remove(s, e)
  field.insert(s, d)
  field.cursorPosition = s + d.length
  field.deselect()
}

// Shared numpad + Escape handling for text fields.
function handleKey(event, field, ctl) {
  if (event.key === Qt.Key_Escape) {
    if (ctl) ctl.close()
    event.accepted = true
    return
  }
  var d = keyToDigit(event.key)
  if (d !== "" && scanCodeIsDigit(event.nativeScanCode, d)) {
    insertDigit(field, d)
    event.accepted = true
    return
  }
  if (event.key === Qt.Key_unknown) {
    d = numpadDigitFromScan(event.nativeScanCode)
    if (d !== "") {
      insertDigit(field, d)
      event.accepted = true
    }
  }
}