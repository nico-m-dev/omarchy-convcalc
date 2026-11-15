import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "keys.js" as KeyFix
import "units.js" as Units

// Calculator bodies (v1: alcohol dilution, fuel cost). Reads the inputs from
// the panel root through `ctl`, forwards edits, and shows the computed result
// or an error. The visible body follows `ctl.currentCalc`; both keep their
// values so switching calculators does not lose state.
Item {
  id: view

  property QtObject ctl: null

  visible: ctl && ctl.mode === "calc"
  height: visible ? body.implicitHeight : 0
  implicitHeight: height
  width: parent ? parent.width : 0

  readonly property bool editing: strengthField.activeFocus
    || volumeField.activeFocus
    || targetField.activeFocus
    || volumeDrop.popupOpen
    || distanceField.activeFocus
    || consumptionField.activeFocus
    || priceField.activeFocus
    || distanceDrop.popupOpen
    || fuelSystemDrop.popupOpen
    || powerField.activeFocus
    || timeField.activeFocus
    || elecPriceField.activeFocus
    || applianceDrop.popupOpen
    || powerUnitDrop.popupOpen
    || timeUnitDrop.popupOpen
    || daysDrop.popupOpen
    || currencyDrop.popupOpen

  readonly property color textColor: ctl ? ctl.textColor : Commons.Color.popups.text
  readonly property color dimColor: ctl ? ctl.dimText : Commons.Color.popups.text
  readonly property color accentColor: ctl ? ctl.accentColor : Commons.Color.accent
  readonly property color warnColor: ctl ? ctl.warnColor : Commons.Color.urgent
  readonly property string fontFam: ctl ? ctl.fontFam : Style.font.family

  readonly property bool alcoholVisible: ctl && ctl.currentCalc === "alcohol"
  readonly property bool fuelVisible: ctl && ctl.currentCalc === "fuel"
  readonly property bool electricityVisible: ctl && ctl.currentCalc === "electricity"

  // Fixed + proportional widths for the electricity results table.
  readonly property real tableLeft: Style.space(96)
  readonly property real tableUse: Math.max(Style.space(78), (view.width - view.tableLeft) * 0.55)

  // Pushes the panel's current values back into the editable fields, so a
  // programmatic change (appliance preset, reset) shows up even after a user
  // edit has broken the `text` binding. Only assigns when the text differs,
  // so the initial no-op run keeps the living bindings intact.
  function syncFields() {
    if (!ctl) return
    if (strengthField.text !== ctl.calcStrength) strengthField.text = ctl.calcStrength
    if (volumeField.text !== ctl.calcVolume) volumeField.text = ctl.calcVolume
    if (targetField.text !== ctl.calcTarget) targetField.text = ctl.calcTarget
    if (distanceField.text !== ctl.fuelDistance) distanceField.text = ctl.fuelDistance
    if (consumptionField.text !== ctl.fuelConsumption) consumptionField.text = ctl.fuelConsumption
    if (priceField.text !== ctl.fuelPrice) priceField.text = ctl.fuelPrice
    if (powerField.text !== ctl.elecPower) powerField.text = ctl.elecPower
    if (timeField.text !== ctl.elecTime) timeField.text = ctl.elecTime
    if (elecPriceField.text !== ctl.elecPrice) elecPriceField.text = ctl.elecPrice
  }

  // Resyncs the dropdowns (their `value` binding breaks on first selection).
  function syncDropdowns() {
    if (!ctl) return
    Qt.callLater(function() {
      if (ctl.currentCalc === "alcohol") volumeDrop.value = ctl.calcVolumeUnit
      else if (ctl.currentCalc === "fuel") {
        distanceDrop.value = ctl.fuelDistUnit
        fuelSystemDrop.value = ctl.fuelUnitSystem
      } else if (ctl.currentCalc === "electricity") {
        applianceDrop.value = ctl.elecAppliance
        powerUnitDrop.value = ctl.elecPowerUnit
        timeUnitDrop.value = ctl.elecTimeUnit
        daysDrop.value = ctl.elecDays
        currencyDrop.value = ctl.elecCurrency
      }
    })
  }

  Connections {
    target: ctl
    function onModeChanged() {
      if (!ctl || ctl.mode !== "calc") return
      view.syncFields()
      view.syncDropdowns()
    }
    function onCurrentCalcChanged() {
      view.syncDropdowns()
    }
    function onTextsChanged() {
      view.syncFields()
    }
    function onResetDone() {
      view.syncFields()
      view.syncDropdowns()
    }
  }

  Column {
    id: body
    width: parent.width
    spacing: Style.spacing.lg

    // ---- Toolbar: reset ----------------------------------------------------
    // Plain Item, not Row: the reset button is anchored right, and anchors
    // on direct children of a Row are ignored (Qt warns and misplaces it).
    Item {
      width: parent.width
      height: resetButton.implicitHeight

      Button {
        id: resetButton
        anchors.right: parent.right
        iconText: "↺"
        bordered: true
        tooltipText: "Reset the values"
        foreground: view.textColor
        accent: view.accentColor
        onClicked: if (ctl) ctl.resetCalc()
      }
    }

    // ------------------------------------------------------------------
    // Alcohol dilution
    // ------------------------------------------------------------------
    Column {
      visible: view.alcoholVisible
      width: parent.width
      spacing: Style.spacing.lg

      // ---- Spirit strength (%) ----------------------------------------
      Column {
        width: parent.width
        spacing: Style.spacing.labelGap

        Text {
          textFormat: Text.PlainText
          text: "Current strength (%)"
          font.family: view.fontFam
          font.pixelSize: Style.font.caption
          font.bold: true
          color: view.dimColor
        }

        Row {
          width: parent.width
          spacing: Style.spacing.md

          TextField {
            id: strengthField
            width: parent.width - strengthSuffix.width - parent.spacing
            height: Style.spacing.controlHeight
            text: ctl ? ctl.calcStrength : ""
            placeholderText: "0"
            foreground: view.textColor
            accent: view.accentColor
            font.family: view.fontFam
            onTextChanged: {
              var t = strengthField.text
              if (!ctl || t === ctl.calcStrength) return
              ctl.calcStrength = t
              ctl.calcFieldEdited()
            }
            Keys.onPressed: function(event) { KeyFix.handleKey(event, strengthField, ctl) }
          }

          Text {
            textFormat: Text.PlainText
            id: strengthSuffix
            anchors.verticalCenter: parent.verticalCenter
            width: Style.space(32)
            horizontalAlignment: Text.AlignLeft
            text: "%"
            font.family: view.fontFam
            font.pixelSize: Style.font.bodySmall
            color: view.dimColor
          }
        }
      }

      // ---- Spirit volume -----------------------------------------------
      Column {
        width: parent.width
        spacing: Style.spacing.labelGap

        Text {
          textFormat: Text.PlainText
          text: "Spirit volume"
          font.family: view.fontFam
          font.pixelSize: Style.font.caption
          font.bold: true
          color: view.dimColor
        }

        Row {
          width: parent.width
          spacing: Style.spacing.md

          TextField {
            id: volumeField
            width: parent.width - volumeDrop.width - parent.spacing
            height: Style.spacing.controlHeight
            text: ctl ? ctl.calcVolume : ""
            placeholderText: "0"
            foreground: view.textColor
            accent: view.accentColor
            font.family: view.fontFam
            onTextChanged: {
              var t = volumeField.text
              if (!ctl || t === ctl.calcVolume) return
              ctl.calcVolume = t
              ctl.calcFieldEdited()
            }
            Keys.onPressed: function(event) { KeyFix.handleKey(event, volumeField, ctl) }
          }

          UnitDropdown {
            id: volumeDrop
            width: Style.space(120)
            options: [
              { value: "mL", label: "milliliter (mL)" },
              { value: "L", label: "liter (L)" },
              { value: "floz", label: "fluid ounce (fl oz)" },
              { value: "cup", label: "cup" },
              { value: "pt", label: "pint (pt)" },
              { value: "qt", label: "quart (qt)" },
              { value: "gal", label: "gallon (gal)" }
            ]
            value: ctl ? ctl.calcVolumeUnit : "mL"
            showLabel: false
            rowHeight: Style.spacing.controlHeight
            foreground: view.textColor
            accent: view.accentColor
            onChanged: { var v = volumeDrop.value; if (ctl) ctl.setCalcVolumeUnit(v) }
          }
        }
      }

      // ---- Target (%) ----------------------------------------------------
      Column {
        width: parent.width
        spacing: Style.spacing.labelGap

        Text {
          textFormat: Text.PlainText
          text: "Target (%)"
          font.family: view.fontFam
          font.pixelSize: Style.font.caption
          font.bold: true
          color: view.dimColor
        }

        Row {
          width: parent.width
          spacing: Style.spacing.md

          TextField {
            id: targetField
            width: parent.width - targetSuffix.width - parent.spacing
            height: Style.spacing.controlHeight
            text: ctl ? ctl.calcTarget : ""
            placeholderText: "0"
            foreground: view.textColor
            accent: view.accentColor
            font.family: view.fontFam
            onTextChanged: {
              var t = targetField.text
              if (!ctl || t === ctl.calcTarget) return
              ctl.calcTarget = t
              ctl.calcFieldEdited()
            }
            Keys.onPressed: function(event) { KeyFix.handleKey(event, targetField, ctl) }
          }

          Text {
            textFormat: Text.PlainText
            id: targetSuffix
            anchors.verticalCenter: parent.verticalCenter
            width: Style.space(32)
            horizontalAlignment: Text.AlignLeft
            text: "%"
            font.family: view.fontFam
            font.pixelSize: Style.font.bodySmall
            color: view.dimColor
          }
        }
      }

      // ---- Result ---------------------------------------------------------
      PanelSeparator {
        width: parent.width
        foreground: view.textColor
      }

      Column {
        width: parent.width
        spacing: Style.spacing.md

        Text {
          textFormat: Text.PlainText
          id: formula
          visible: !ctl || (!ctl.calcWater && !ctl.calcError)
          text: "C1 · V1 = C2 · V2"
          font.family: view.fontFam
          font.pixelSize: Style.font.caption
          color: view.dimColor
        }

        ResultRow {
          visible: ctl && !!ctl.calcWater
          label: "Water to add"
          value: ctl ? ctl.calcWater : ""
          fontFamily: view.fontFam
          labelColor: view.dimColor
          valueColor: view.textColor
        }

        ResultRow {
          visible: ctl && !!ctl.calcTotal
          label: "Total volume"
          value: ctl ? ctl.calcTotal : ""
          fontFamily: view.fontFam
          labelColor: view.dimColor
          valueColor: view.textColor
        }

        Text {
          textFormat: Text.PlainText
          visible: ctl && !!ctl.calcError
          text: ctl ? ctl.calcError : ""
          font.family: view.fontFam
          font.pixelSize: Style.font.bodySmall
          color: view.warnColor
          wrapMode: Text.WordWrap
          width: parent.width
        }

        Text {
          textFormat: Text.PlainText
          visible: ctl && !!ctl.calcInfo
          text: ctl ? ctl.calcInfo : ""
          font.family: view.fontFam
          font.pixelSize: Style.font.caption
          color: view.dimColor
          wrapMode: Text.WordWrap
          width: parent.width
        }
      }
    }

    // ------------------------------------------------------------------
    // Fuel cost
    // ------------------------------------------------------------------
    Column {
      visible: view.fuelVisible
      width: parent.width
      spacing: Style.spacing.lg

      // ---- Fuel units ------------------------------------------------------
      Column {
        width: parent.width
        spacing: Style.spacing.labelGap

        Text {
          textFormat: Text.PlainText
          text: "Fuel units"
          font.family: view.fontFam
          font.pixelSize: Style.font.caption
          font.bold: true
          color: view.dimColor
        }

        UnitDropdown {
          id: fuelSystemDrop
          width: parent.width
          options: [
            { value: "metric", label: "Metric (L/100 km)" },
            { value: "us", label: "US / Imperial (mpg)" }
          ]
          value: ctl ? ctl.fuelUnitSystem : "metric"
          showLabel: false
          rowHeight: Style.spacing.controlHeight
          foreground: view.textColor
          accent: view.accentColor
          onChanged: { var v = fuelSystemDrop.value; if (ctl) ctl.setFuelUnitSystem(v) }
        }
      }

      // ---- Distance --------------------------------------------------------
      Column {
        width: parent.width
        spacing: Style.spacing.labelGap

        Text {
          textFormat: Text.PlainText
          text: "Distance"
          font.family: view.fontFam
          font.pixelSize: Style.font.caption
          font.bold: true
          color: view.dimColor
        }

        Row {
          width: parent.width
          spacing: Style.spacing.md

          TextField {
            id: distanceField
            width: parent.width - distanceDrop.width - parent.spacing
            height: Style.spacing.controlHeight
            text: ctl ? ctl.fuelDistance : ""
            placeholderText: "0"
            foreground: view.textColor
            accent: view.accentColor
            font.family: view.fontFam
            onTextChanged: {
              var t = distanceField.text
              if (!ctl || t === ctl.fuelDistance) return
              ctl.fuelDistance = t
              ctl.fuelCompute()
            }
            Keys.onPressed: function(event) { KeyFix.handleKey(event, distanceField, ctl) }
          }

          UnitDropdown {
            id: distanceDrop
            width: Style.space(96)
            options: [
              { value: "km", label: "kilometer (km)" },
              { value: "mi", label: "mile (mi)" }
            ]
            value: ctl ? ctl.fuelDistUnit : "km"
            showLabel: false
            rowHeight: Style.spacing.controlHeight
            foreground: view.textColor
            accent: view.accentColor
            onChanged: { var v = distanceDrop.value; if (ctl) ctl.setFuelDistUnit(v) }
          }
        }
      }

      // ---- Fuel consumption ------------------------------------------------
      Column {
        width: parent.width
        spacing: Style.spacing.labelGap

        Text {
          textFormat: Text.PlainText
          text: ctl && ctl.fuelUnitSystem === "us"
            ? "Fuel consumption (mpg)"
            : "Fuel consumption (L/100 km)"
          font.family: view.fontFam
          font.pixelSize: Style.font.caption
          font.bold: true
          color: view.dimColor
        }

        TextField {
          id: consumptionField
          width: parent.width
          height: Style.spacing.controlHeight
          text: ctl ? ctl.fuelConsumption : ""
          placeholderText: "0"
          foreground: view.textColor
          accent: view.accentColor
          font.family: view.fontFam
          onTextChanged: {
            var t = consumptionField.text
            if (!ctl || t === ctl.fuelConsumption) return
            ctl.fuelConsumption = t
            ctl.fuelCompute()
          }
          Keys.onPressed: function(event) { KeyFix.handleKey(event, consumptionField, ctl) }
        }
      }

      // ---- Fuel price ------------------------------------------------------
      Column {
        width: parent.width
        spacing: Style.spacing.labelGap

        Text {
          textFormat: Text.PlainText
          text: ctl && ctl.fuelUnitSystem === "us"
            ? "Fuel price (per gallon)"
            : "Fuel price (per liter)"
          font.family: view.fontFam
          font.pixelSize: Style.font.caption
          font.bold: true
          color: view.dimColor
        }

        TextField {
          id: priceField
          width: parent.width
          height: Style.spacing.controlHeight
          text: ctl ? ctl.fuelPrice : ""
          placeholderText: "0"
          foreground: view.textColor
          accent: view.accentColor
          font.family: view.fontFam
          onTextChanged: {
            var t = priceField.text
            if (!ctl || t === ctl.fuelPrice) return
            ctl.fuelPrice = t
            ctl.fuelCompute()
          }
          Keys.onPressed: function(event) { KeyFix.handleKey(event, priceField, ctl) }
        }
      }

      // ---- Result -----------------------------------------------------------
      PanelSeparator {
        width: parent.width
        foreground: view.textColor
      }

      Column {
        width: parent.width
        spacing: Style.spacing.md

        Text {
          textFormat: Text.PlainText
          visible: !ctl || (!ctl.fuelUsed && !ctl.fuelError)
          text: ctl && ctl.fuelUnitSystem === "us"
            ? "fuel = distance ÷ mpg"
            : "fuel = distance × consumption ÷ 100"
          font.family: view.fontFam
          font.pixelSize: Style.font.caption
          color: view.dimColor
        }

        ResultRow {
          visible: ctl && !!ctl.fuelUsed
          label: "Fuel needed"
          value: ctl ? ctl.fuelUsed : ""
          fontFamily: view.fontFam
          labelColor: view.dimColor
          valueColor: view.textColor
        }

        ResultRow {
          visible: ctl && !!ctl.fuelCostResult
          label: "Total cost"
          value: ctl ? ctl.fuelCostResult : ""
          fontFamily: view.fontFam
          labelColor: view.dimColor
          valueColor: view.textColor
        }

        Text {
          textFormat: Text.PlainText
          visible: ctl && !!ctl.fuelError
          text: ctl ? ctl.fuelError : ""
          font.family: view.fontFam
          font.pixelSize: Style.font.bodySmall
          color: view.warnColor
          wrapMode: Text.WordWrap
          width: parent.width
        }
      }
    }

    // ------------------------------------------------------------------
    // Electricity cost
    // ------------------------------------------------------------------
    Column {
      visible: view.electricityVisible
      width: parent.width
      spacing: Style.spacing.lg

      // ---- Appliance preset ----------------------------------------------
      Column {
        width: parent.width
        spacing: Style.spacing.labelGap

        Text {
          textFormat: Text.PlainText
          text: "Appliance"
          font.family: view.fontFam
          font.pixelSize: Style.font.caption
          font.bold: true
          color: view.dimColor
        }

        UnitDropdown {
          id: applianceDrop
          width: parent.width
          options: Units.ELECTRIC_APPLIANCES.map(function(a) {
            return a.watts > 0
              ? { value: a.id, label: a.label + " (" + a.watts + " W)" }
              : { value: a.id, label: a.label }
          })
          value: ctl ? ctl.elecAppliance : "custom"
          showLabel: false
          rowHeight: Style.spacing.controlHeight
          foreground: view.textColor
          accent: view.accentColor
          onChanged: { var v = applianceDrop.value; if (ctl) ctl.setElecAppliance(v) }
        }
      }

      // ---- Power consumption ----------------------------------------------
      Column {
        width: parent.width
        spacing: Style.spacing.labelGap

        Text {
          textFormat: Text.PlainText
          text: "Power consumption"
          font.family: view.fontFam
          font.pixelSize: Style.font.caption
          font.bold: true
          color: view.dimColor
        }

        Row {
          width: parent.width
          spacing: Style.spacing.md

          TextField {
            id: powerField
            width: parent.width - powerUnitDrop.width - parent.spacing
            height: Style.spacing.controlHeight
            text: ctl ? ctl.elecPower : ""
            placeholderText: "0"
            foreground: view.textColor
            accent: view.accentColor
            font.family: view.fontFam
            onTextChanged: {
              var t = powerField.text
              if (!ctl || t === ctl.elecPower) return
              ctl.elecPower = t
              ctl.elecCompute()
            }
            Keys.onPressed: function(event) { KeyFix.handleKey(event, powerField, ctl) }
          }

          UnitDropdown {
            id: powerUnitDrop
            width: Style.space(96)
            options: [
              { value: "W", label: "watts (W)" },
              { value: "kW", label: "kilowatts (kW)" }
            ]
            value: ctl ? ctl.elecPowerUnit : "W"
            showLabel: false
            rowHeight: Style.spacing.controlHeight
            foreground: view.textColor
            accent: view.accentColor
            onChanged: { var v = powerUnitDrop.value; if (ctl) ctl.setElecPowerUnit(v) }
          }
        }
      }

      // ---- Time used per day ----------------------------------------------
      Column {
        width: parent.width
        spacing: Style.spacing.labelGap

        Text {
          textFormat: Text.PlainText
          text: "Time used per day"
          font.family: view.fontFam
          font.pixelSize: Style.font.caption
          font.bold: true
          color: view.dimColor
        }

        Row {
          width: parent.width
          spacing: Style.spacing.md

          TextField {
            id: timeField
            width: parent.width - timeUnitDrop.width - parent.spacing
            height: Style.spacing.controlHeight
            text: ctl ? ctl.elecTime : ""
            placeholderText: "0"
            foreground: view.textColor
            accent: view.accentColor
            font.family: view.fontFam
            onTextChanged: {
              var t = timeField.text
              if (!ctl || t === ctl.elecTime) return
              ctl.elecTime = t
              ctl.elecCompute()
            }
            Keys.onPressed: function(event) { KeyFix.handleKey(event, timeField, ctl) }
          }

          UnitDropdown {
            id: timeUnitDrop
            width: Style.space(120)
            options: [
              { value: "hours", label: "hours (h)" },
              { value: "minutes", label: "minutes (min)" }
            ]
            value: ctl ? ctl.elecTimeUnit : "hours"
            showLabel: false
            rowHeight: Style.spacing.controlHeight
            foreground: view.textColor
            accent: view.accentColor
            onChanged: { var v = timeUnitDrop.value; if (ctl) ctl.setElecTimeUnit(v) }
          }
        }
      }

      // ---- Days used per week ---------------------------------------------
      Column {
        width: parent.width
        spacing: Style.spacing.labelGap

        Text {
          textFormat: Text.PlainText
          text: "Days used per week"
          font.family: view.fontFam
          font.pixelSize: Style.font.caption
          font.bold: true
          color: view.dimColor
        }

        UnitDropdown {
          id: daysDrop
          width: parent.width
          options: [1, 2, 3, 4, 5, 6, 7].map(function(d) {
            return { value: String(d), label: d + (d === 1 ? " day" : " days") }
          })
          value: ctl ? ctl.elecDays : "7"
          showLabel: false
          rowHeight: Style.spacing.controlHeight
          foreground: view.textColor
          accent: view.accentColor
          onChanged: { var v = daysDrop.value; if (ctl) ctl.setElecDays(v) }
        }
      }

      // ---- Electricity price ----------------------------------------------
      Column {
        width: parent.width
        spacing: Style.spacing.labelGap

        Text {
          textFormat: Text.PlainText
          text: "Electricity price per kWh"
          font.family: view.fontFam
          font.pixelSize: Style.font.caption
          font.bold: true
          color: view.dimColor
        }

        Row {
          width: parent.width
          spacing: Style.spacing.md

          UnitDropdown {
            id: currencyDrop
            width: Style.space(72)
            options: [
              { value: "$", label: "Dollar ($)" },
              { value: "€", label: "Euro (€)" },
              { value: "£", label: "Pound (£)" },
              { value: "₹", label: "Rupee (₹)" },
              { value: "¥", label: "Yen (¥)" }
            ]
            value: ctl ? ctl.elecCurrency : "€"
            showLabel: false
            rowHeight: Style.spacing.controlHeight
            foreground: view.textColor
            accent: view.accentColor
            onChanged: { var v = currencyDrop.value; if (ctl) ctl.setElecCurrency(v) }
          }

          TextField {
            id: elecPriceField
            width: parent.width - currencyDrop.width - parent.spacing
            height: Style.spacing.controlHeight
            text: ctl ? ctl.elecPrice : ""
            placeholderText: "0"
            foreground: view.textColor
            accent: view.accentColor
            font.family: view.fontFam
            onTextChanged: {
              var t = elecPriceField.text
              if (!ctl || t === ctl.elecPrice) return
              ctl.elecPrice = t
              ctl.elecCompute()
            }
            Keys.onPressed: function(event) { KeyFix.handleKey(event, elecPriceField, ctl) }
          }
        }
      }

      // ---- Result ------------------------------------------------------------
      PanelSeparator {
        width: parent.width
        foreground: view.textColor
      }

      Column {
        width: parent.width
        spacing: Style.spacing.md

        Text {
          textFormat: Text.PlainText
          visible: !ctl || (!ctl.elecCostDay && !ctl.elecError)
          text: "kWh/day = W × h ÷ 1000"
          font.family: view.fontFam
          font.pixelSize: Style.font.caption
          color: view.dimColor
        }

        ResultRow {
          visible: ctl && !!ctl.elecCostDay
          label: "Cost per day"
          value: ctl ? ctl.elecCostDay : ""
          fontFamily: view.fontFam
          labelColor: view.dimColor
          valueColor: view.textColor
        }

        ResultRow {
          visible: ctl && !!ctl.elecCostYear
          label: "Yearly electricity cost"
          value: ctl ? ctl.elecCostYear : ""
          fontFamily: view.fontFam
          labelColor: view.dimColor
          valueColor: view.textColor
        }

        Text {
          textFormat: Text.PlainText
          visible: ctl && !!ctl.elecError
          text: ctl ? ctl.elecError : ""
          font.family: view.fontFam
          font.pixelSize: Style.font.bodySmall
          color: view.warnColor
          wrapMode: Text.WordWrap
          width: parent.width
        }

        // ---- Usage/cost table over day/week/month/year ----------------------
        Column {
          width: parent.width
          spacing: Style.spacing.labelGap
          visible: ctl && !!ctl.elecCostDay

          Row {
            width: parent.width

            Text {
              textFormat: Text.PlainText
              width: view.tableLeft
              text: "Time span"
              font.family: view.fontFam
              font.pixelSize: Style.font.caption
              font.bold: true
              color: view.dimColor
            }

            Text {
              textFormat: Text.PlainText
              width: view.tableUse
              text: "Use"
              font.family: view.fontFam
              font.pixelSize: Style.font.caption
              font.bold: true
              color: view.dimColor
            }

            Text {
              textFormat: Text.PlainText
              width: parent.width - view.tableLeft - view.tableUse
              text: "Cost"
              horizontalAlignment: Text.AlignRight
              font.family: view.fontFam
              font.pixelSize: Style.font.caption
              font.bold: true
              color: view.dimColor
            }
          }

          Repeater {
            model: ctl ? ctl.elecSpans : []

            delegate: Row {
              required property var modelData
              width: parent.width
              height: Style.space(24)

              Text {
                textFormat: Text.PlainText
                width: view.tableLeft
                text: modelData.label
                font.family: view.fontFam
                font.pixelSize: Style.font.bodySmall
                color: view.textColor
                elide: Text.ElideRight
              }

              Text {
                textFormat: Text.PlainText
                width: view.tableUse
                text: modelData.use
                font.family: view.fontFam
                font.pixelSize: Style.font.bodySmall
                color: view.textColor
                elide: Text.ElideRight
              }

              Text {
                textFormat: Text.PlainText
                width: view.width - view.tableLeft - view.tableUse
                text: modelData.cost
                horizontalAlignment: Text.AlignRight
                font.family: view.fontFam
                font.pixelSize: Style.font.bodySmall
                color: view.textColor
                elide: Text.ElideRight
              }
            }
          }
        }
      }
    }
  }
}