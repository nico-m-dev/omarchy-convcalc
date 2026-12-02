#!/usr/bin/env node

// Regression tests for the read-only numeric editor. keys.js is plain QML
// JavaScript, so it can run under Node with the Qt key constants stubbed.

const assert = require("node:assert");
const fs = require("node:fs");
const path = require("node:path");
const vm = require("node:vm");

const Qt = {
  Key_Insert: 1,
  Key_End: 2,
  Key_Down: 3,
  Key_PageDown: 4,
  Key_Left: 5,
  Key_Right: 6,
  Key_Home: 7,
  Key_Up: 8,
  Key_PageUp: 9,
  Key_Delete: 10,
  Key_Clear: 11,
  Key_Minus: 12,
  Key_unknown: 13,
  Key_Backspace: 14,
  Key_Tab: 15,
  Key_Return: 16,
  Key_Enter: 17,
  Key_V: 18,
  Key_0: 100,
  ControlModifier: 0x04000000,
  ShiftModifier: 0x02000000,
  AltModifier: 0x08000000,
  MetaModifier: 0x10000000
};

const source = fs.readFileSync(path.join(__dirname, "..", "keys.js"), "utf8")
  + "\n;({ numericEdit, numericChar, editRange });";
const KeyFix = vm.runInNewContext(source, { Qt });

function field(text, cursor, selectionStart, selectionEnd) {
  return {
    text,
    cursorPosition: cursor,
    selectionStart: selectionStart === undefined ? cursor : selectionStart,
    selectionEnd: selectionEnd === undefined ? cursor : selectionEnd,
    maxLength: 32
  };
}

function event(key, text, modifiers, scanCode) {
  return {
    key,
    text: text || "",
    modifiers: modifiers || 0,
    nativeScanCode: scanCode || 0,
    accepted: false
  };
}

function edit(f, e) {
  return KeyFix.numericEdit(e, f);
}

// Typing a decimal value.
let f = field("", 0);
for (const [key, text] of [[49, "1"], [50, "2"]]) {
  const result = edit(f, event(key, text));
  f = field(result.text, result.caret);
}
let result = edit(f, event(46, "."));
f = field(result.text, result.caret);
result = edit(f, event(53, "5"));
f = field(result.text, result.caret);
assert.equal(f.text, "12.5");
assert.equal(edit(f, event(46, ".")), null, "second decimal separator is rejected");
assert.equal(edit(f, event(97, "a")), null, "letters are not numeric input");

// Deletion and selection replacement.
assert.deepEqual(edit(field("12.5", 4), event(Qt.Key_Backspace)), { text: "12.", caret: 3 });
assert.deepEqual(edit(field("12.5", 2, 2, 4), event(Qt.Key_Backspace)), { text: "12", caret: 2 });
assert.deepEqual(edit(field("12.5", 2, 2, 4), event(53, "5")), { text: "125", caret: 3 });
assert.deepEqual(edit(field("12.5", 0), event(Qt.Key_Delete)), { text: "2.5", caret: 0 });
assert.equal(edit(field("12.5", 0), event(Qt.Key_Backspace)), null);

// Sign and comma separators.
assert.deepEqual(edit(field("", 0), event(Qt.Key_Minus, "-", 0, 74)), { text: "-", caret: 1 });
assert.equal(edit(field("1", 1), event(Qt.Key_Minus, "-", 0, 74)), null);
assert.deepEqual(edit(field("1", 1), event(44, ",")), { text: "1,", caret: 2 });

// Numpad with NumLock off arrives as navigation keys; the scan code gates it.
assert.deepEqual(edit(field("", 0), event(Qt.Key_Left, "", 0, 75)), { text: "4", caret: 1 });
assert.deepEqual(edit(field("", 0), event(Qt.Key_unknown, "", 0, 76)), { text: "5", caret: 1 });

// Scientific notation emitted by formatValue() stays editable.
result = edit(field("6.2137119224e-13", 16), event(51, "3"));
assert.deepEqual(result, { text: "6.2137119224e-133", caret: 17 });
result = edit(field("6.2137119224e-13", 16), event(Qt.Key_Backspace));
assert.deepEqual(result, { text: "6.2137119224e-1", caret: 15 });
result = edit(field("1e+24", 5), event(53, "5"));
assert.deepEqual(result, { text: "1e+245", caret: 6 });
assert.equal(edit(field("1e+24", 1), event(101, "e")), null, "a second exponent is rejected");

// Navigation and paste shortcuts.
assert.equal(edit(field("1", 1), event(Qt.Key_Left)), null, "navigation stays native");
const paste = event(Qt.Key_V, "", Qt.ControlModifier);
assert.equal(edit(field("1", 1), paste), null);
assert.equal(paste.accepted, true, "Ctrl+V is consumed");
const shiftInsert = event(Qt.Key_Insert, "", Qt.ShiftModifier);
assert.equal(edit(field("1", 1), shiftInsert), null);
assert.equal(shiftInsert.accepted, true, "Shift+Insert is consumed");

// Length cap.
assert.equal(edit(field("x".repeat(32), 32), event(49, "1")), null);

console.log("keys.js numericEdit: all assertions passed");
