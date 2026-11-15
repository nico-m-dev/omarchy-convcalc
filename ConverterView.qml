import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "units.js" as Units
import "keys.js" as KeyFix

// Converter body: From/To rows with editable value fields and unit dropdowns,
// plus the swap button. All state lives on the panel root (`ctl`), so this
// view only binds and forwards edits.
Item {
  id: view

  property QtObject ctl: null

  visible: ctl && ctl.mode === "conv"
  height: visible ? body.implicitHeight : 0
  implicitHeight: height
  width: parent ? parent.width : 0

  readonly property bool editing: fromField.activeFocus
    || toField.activeFocus
    || fromDrop.popupOpen
    || toDrop.popupOpen

  readonly property real valueFieldWidth: Style.space(140)

  function syncTexts() {
    if (!ctl) return
    if (fromField.text !== ctl.fromText) fromField.text = ctl.fromText
    if (toField.text !== ctl.toText) toField.text = ctl.toText
  }

  // The built-in Dropdown breaks its own `value` binding the first time a
  // row is selected (it assigns root.value = v internally). After that,
  // unit swaps change ctl.fromUnit/toUnit without the trigger labels
  // following. Sync the trigger values from the panel instead of trusting
  // the binding every time a unit changes.
  function syncUnits() {
    if (!ctl) return
    Qt.callLater(function() {
      fromDrop.value = ctl.fromUnit
      toDrop.value = ctl.toUnit
    })
  }

  Connections {
    target: ctl
    function onCurrentCategoryChanged() {
      if (!ctl) return
      view.syncUnits()
      view.syncTexts()
    }
    function onFromUnitChanged() {
      view.syncUnits()
    }
    function onToUnitChanged() {
      view.syncUnits()
    }
    function onTextsChanged() {
      view.syncTexts()
    }
  }

  Column {
    id: body
    width: parent.width
    spacing: Style.spacing.lg

    // ---- From -------------------------------------------------------------
    Column {
      width: parent.width
      spacing: Style.spacing.labelGap

      Text {
        textFormat: Text.PlainText
        text: "From"
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
        font.bold: true
        color: ctl ? ctl.dimText : Commons.Color.popups.text
      }

      Row {
        width: parent.width
        spacing: Style.spacing.md

        TextField {
          id: fromField
          width: view.valueFieldWidth
          height: Style.spacing.controlHeight
          text: ctl ? ctl.fromText : ""
          placeholderText: "0"
          foreground: ctl ? ctl.textColor : Commons.Color.popups.text
          accent: ctl ? ctl.accentColor : Commons.Color.accent
          font.family: Style.font.family
          onTextChanged: {
            var t = fromField.text
            if (!ctl || t === ctl.fromText) return
            ctl.fromEdited(t)
          }
          Keys.onPressed: function(event) { KeyFix.handleKey(event, fromField, ctl) }
        }

        UnitDropdown {
          id: fromDrop
          width: parent.width - view.valueFieldWidth - parent.spacing
          options: ctl ? Units.unitOptions(ctl.currentCategory) : []
          value: ctl ? ctl.fromUnit : ""
          showLabel: false
          rowHeight: Style.spacing.controlHeight
          foreground: ctl ? ctl.textColor : Commons.Color.popups.text
          accent: ctl ? ctl.accentColor : Commons.Color.accent
          onChanged: { var v = fromDrop.value; if (ctl) ctl.setFromUnit(v) }
        }
      }
    }

    // ---- Swap / Reset --------------------------------------------------------
    Item {
      width: parent.width
      height: swapButton.implicitHeight

      Row {
        anchors.horizontalCenter: parent.horizontalCenter
        spacing: Style.spacing.sm

        Button {
          id: swapButton
          iconText: "⇄"
          bordered: true
          tooltipText: "Swap the units"
          foreground: ctl ? ctl.textColor : Commons.Color.popups.text
          accent: ctl ? ctl.accentColor : Commons.Color.accent
          onClicked: if (ctl) ctl.swapUnits()
        }

        Button {
          id: resetButton
          iconText: "↺"
          bordered: true
          tooltipText: "Reset the value"
          foreground: ctl ? ctl.textColor : Commons.Color.popups.text
          accent: ctl ? ctl.accentColor : Commons.Color.accent
          onClicked: if (ctl) ctl.resetConverter()
        }
      }
    }

    // ---- To ---------------------------------------------------------------
    Column {
      width: parent.width
      spacing: Style.spacing.labelGap

      Text {
        textFormat: Text.PlainText
        text: "To"
        font.family: Style.font.family
        font.pixelSize: Style.font.caption
        font.bold: true
        color: ctl ? ctl.dimText : Commons.Color.popups.text
      }

      Row {
        width: parent.width
        spacing: Style.spacing.md

        TextField {
          id: toField
          width: view.valueFieldWidth
          height: Style.spacing.controlHeight
          text: ctl ? ctl.toText : ""
          placeholderText: "0"
          foreground: ctl ? ctl.textColor : Commons.Color.popups.text
          accent: ctl ? ctl.accentColor : Commons.Color.accent
          font.family: Style.font.family
          onTextChanged: {
            var t = toField.text
            if (!ctl || t === ctl.toText) return
            ctl.toEdited(t)
          }
          Keys.onPressed: function(event) { KeyFix.handleKey(event, toField, ctl) }
        }

        UnitDropdown {
          id: toDrop
          width: parent.width - view.valueFieldWidth - parent.spacing
          options: ctl ? Units.unitOptions(ctl.currentCategory) : []
          value: ctl ? ctl.toUnit : ""
          showLabel: false
          rowHeight: Style.spacing.controlHeight
          foreground: ctl ? ctl.textColor : Commons.Color.popups.text
          accent: ctl ? ctl.accentColor : Commons.Color.accent
          onChanged: { var v = toDrop.value; if (ctl) ctl.setToUnit(v) }
        }
      }
    }
  }
}