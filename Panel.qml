import QtQuick
import qs.Commons
import qs.Commons as Commons
import qs.Ui
import "units.js" as Units
import "calculators.js" as Calc

// Main panel for the Unit Converter. Owns all runtime state (mode, current
// converter, units, values) and persistence; the converter and calculator
// bodies are separate files that read and poke this state through `ctl`.
Panel {
  id: root
  moduleName: "io.github.nico-m-dev.convcalc"
  manageIpc: false

  property var anchorItem: null
  property var hostWidget: null
  readonly property var barIdentity: hostWidget || root

  // ---- Switched state -----------------------------------------------------
  property string mode: "conv"               // "conv" | "calc"
  // Empty on purpose: marks "not initialized yet", so the first setCategory()
  // in init() takes the fresh path (computeTo) instead of restoring garbage
  // that saveConverter() would seed for the default category.
  property string currentCategory: ""
  property string currentCalc: "alcohol"

  // ---- Converter state ----------------------------------------------------
  property string fromUnit: "meter"
  property string toUnit: "foot"
  property string fromText: "1"
  property string toText: "1"
  property bool activeFrom: true

  // ---- Calculator state (alcohol dilution) --------------------------------
  property string calcStrength: ""
  property string calcVolume: ""
  property string calcVolumeUnit: "mL"
  property string calcTarget: ""
  property string calcWater: ""
  property string calcTotal: ""
  property string calcError: ""
  property string calcInfo: ""

  // ---- Calculator state (fuel cost) ---------------------------------------
  property string fuelDistance: ""
  property string fuelDistUnit: "km"
  property string fuelUnitSystem: "metric"     // "metric" (L/100 km) | "us" (mpg)
  property string fuelConsumption: ""
  property string fuelPrice: ""
  property string fuelUsed: ""
  property string fuelCostResult: ""
  property string fuelError: ""

  // ---- Calculator state (electricity cost) --------------------------------
  property string elecAppliance: "custom"
  property string elecPower: ""
  property string elecPowerUnit: "W"
  property string elecTime: ""
  property string elecTimeUnit: "hours"
  property string elecDays: "7"
  property string elecPrice: ""
  property string elecCurrency: "€"
  property var elecSpans: []
  property string elecCostDay: ""
  property string elecCostYear: ""
  property string elecError: ""

  // ---- Derived ------------------------------------------------------------
  readonly property bool stripIsCalc: root.mode === "calc"
  readonly property var stripModel: root.stripIsCalc
    ? Units.CALCULATORS.map(function(c) { return c.id })
    : Units.categoryOrder()

  readonly property color textColor: Commons.Color.popups.text
  readonly property color dimText: Qt.darker(Commons.Color.popups.text, 1.35)
  readonly property color accentColor: Commons.Color.accent
  readonly property color warnColor: root.bar ? root.bar.urgent : Commons.Color.urgent
  readonly property string fontFam: Style.font.family

  // ---- Signals ------------------------------------------------------------
  signal textsChanged()
  signal resetDone()

  // ---- Init + persistence -------------------------------------------------
  property bool _inited: false
  property bool _initedFromStored: false
  property bool _persisted: false

  // The bar first injects an empty settings object, then the widget's real
  // shell.json entry. Initializing on the empty one would mark this panel as
  // initialized and silently drop the saved mode/category/units, so only a
  // non-empty injection may initialize early. open() is the fallback for a
  // fresh widget with no saved settings.
  // A later real entry also gets one chance to replace defaults that were
  // initialized from the empty object, unless this session already persisted
  // something of its own.
  onSettingsChanged: {
    if (!root.hasStoredSettings()) return
    if (!root._inited || (!root._initedFromStored && !root._persisted)) {
      root._inited = false
      root.init()
    }
  }

  function hasStoredSettings() {
    return !!root.settings && Object.keys(root.settings).length > 0
  }

  function open() {
    if (!root._inited) init()
    root.controller.show()
  }

  function init() {
    if (root._inited) return
    root._inited = true
    root._initedFromStored = root.hasStoredSettings()
    root.mode = setting("mode", "conv")
    root.currentCalc = setting("calc", "alcohol")
    // Calculator dropdown selections keep their persisted value across
    // restarts, matching how the converter units persist. Free-text inputs
    // (strength, volume, price, ...) deliberately reset to empty.
    root.calcVolumeUnit = setting("calcVolUnit", "mL")
    root.fuelDistUnit = setting("fuelDistUnit", "km")
    root.fuelUnitSystem = setting("fuelSystem", "metric")
    root.elecAppliance = setting("elecAppliance", "custom")
    root.elecPowerUnit = setting("elecPowerUnit", "W")
    root.elecTimeUnit = setting("elecTimeUnit", "hours")
    root.elecDays = setting("elecDays", "7")
    root.elecCurrency = setting("elecCurrency", "€")
    // A preset appliance is a dropdown choice, not free text. Restore the
    // wattage that choice stands for instead of showing "Phone charger" next
    // to an empty power field after a restart, expressed in the saved unit.
    var appliance = Units.electricAppliance(root.elecAppliance)
    if (appliance && appliance.id !== "custom" && appliance.watts > 0) {
      root.elecPower = root.elecPowerUnit === "kW"
        ? String(appliance.watts / 1000)
        : String(appliance.watts)
    }
    var last = setting("cat", "")
    var start = Units.category(last) ? last : "length"
    root.setCategory(start, true)
  }

  function persist(key, value) {
    root._persisted = true
    var entry = { id: root.moduleName }
    for (var k in root.settings) if (k !== "id") entry[k] = root.settings[k]
    entry[key] = value
    root.settings = entry
    if (root.bar && root.bar.shell && typeof root.bar.shell.updateEntryInline === "function")
      root.bar.shell.updateEntryInline(root.moduleName, entry)
  }

  function unitFromKey(id) { return "u." + id + ".from" }
  function unitToKey(id) { return "u." + id + ".to" }

  function setMode(m) {
    if (m === root.mode) return
    root.mode = m
    persist("mode", m)
    if (m === "conv" && !Units.category(root.currentCategory))
      root.setCategory("length")
  }

  // In-session, per-category converter values so switching categories (or
  // converters -> calculators -> converters) restores where you left off.
  // Deliberately volatile: NOT persisted across shell restarts.
  property var convState: ({})

  function saveConverter(id) {
    if (!Units.category(id)) return
    root.convState[id] = {
      activeFrom: root.activeFrom,
      from: root.fromText,
      to: root.toText
    }
  }

  function setCategory(id, force) {
    if (!Units.category(id) || (!force && id === root.currentCategory)) return
    root.saveConverter(root.currentCategory)
    root.currentCategory = id
    if (!force) persist("cat", id)
    var cat = Units.category(id)
    var f = setting(unitFromKey(id), "")
    var t = setting(unitToKey(id), "")
    root.fromUnit = Units.unit(id, f) ? f : cat.defaultFrom
    root.toUnit = Units.unit(id, t) ? t : cat.defaultTo
    var saved = root.convState[id]
    if (saved) {
      root.activeFrom = saved.activeFrom
      root.fromText = saved.from
      root.toText = saved.to
    } else {
      root.activeFrom = true
      root.fromText = "1"
      root.computeTo()
    }
    root.textsChanged()
  }

  function setCalc(id) {
    if (Units.calculator(id) && id !== root.currentCalc) {
      root.currentCalc = id
      persist("calc", id)
    }
  }

  // ---- Converter math ------------------------------------------------------

  function fromEdited(text) {
    root.activeFrom = true
    root.fromText = text
    root.computeTo()
  }

  function toEdited(text) {
    root.activeFrom = false
    root.toText = text
    root.computeFrom()
  }

  function setFromUnit(key) {
    if (!Units.unit(root.currentCategory, key) || key === root.fromUnit) {
      root.textsChanged()
      return
    }
    root.fromUnit = key
    persist(unitFromKey(root.currentCategory), key)
    root.recompute()
  }

  function setToUnit(key) {
    if (!Units.unit(root.currentCategory, key) || key === root.toUnit) {
      root.textsChanged()
      return
    }
    root.toUnit = key
    persist(unitToKey(root.currentCategory), key)
    root.recompute()
  }

  function swapUnits() {
    var t = root.fromUnit
    root.fromUnit = root.toUnit
    root.toUnit = t
    persist(unitFromKey(root.currentCategory), root.fromUnit)
    persist(unitToKey(root.currentCategory), root.toUnit)
    root.recompute()
  }

  function resetConverter() {
    root.activeFrom = true
    root.fromText = "1"
    root.computeTo()
  }

  function recompute() {
    root.activeFrom ? root.computeTo() : root.computeFrom()
  }

  function computeTo() {
    var v = Units.parseValue(root.fromText)
    root.toText = isNaN(v)
      ? "—"
      : Units.formatValue(Units.convert(root.currentCategory, root.fromUnit, root.toUnit, v))
    root.textsChanged()
  }

  function computeFrom() {
    var v = Units.parseValue(root.toText)
    root.fromText = isNaN(v)
      ? "—"
      : Units.formatValue(Units.convert(root.currentCategory, root.toUnit, root.fromUnit, v))
    root.textsChanged()
  }

  // ---- Calculator math -----------------------------------------------------

  // Volume conversion factors to mL
  readonly property var calcVolumeToMl: ({
    "mL": 1,
    "L": 1000,
    "floz": 29.5735295625,
    "cup": 236.5882365,
    "pt": 473.176473,
    "qt": 946.352946,
    "gal": 3785.411784
  })

  // Short labels for result display
  readonly property var calcVolumeLabels: ({
    "mL": "mL",
    "L": "L",
    "floz": "fl oz",
    "cup": "cup",
    "pt": "pt",
    "qt": "qt",
    "gal": "gal"
  })

  function calcVolumeLabel(unitKey) {
    return root.calcVolumeLabels[unitKey] || unitKey
  }

  function setCalcVolumeUnit(v) {
    root.calcVolumeUnit = v
    root.persist("calcVolUnit", v)
    root.calcCompute()
  }

  function calcFieldEdited() {
    root.calcCompute()
  }

  function calcCompute() {
    var s = Units.parseValue(root.calcStrength)
    var vol = Units.parseValue(root.calcVolume)
    var t = Units.parseValue(root.calcTarget)
    if (isNaN(s) || isNaN(vol) || isNaN(t)) {
      root.calcWater = ""
      root.calcTotal = ""
      root.calcInfo = ""
      var empty = root.calcStrength === "" && root.calcVolume === "" && root.calcTarget === ""
      root.calcError = empty ? "" : "Please enter valid numbers for strength, volume and target %."
      return
    }
    // Convert input volume to mL for the calculation
    var factor = root.calcVolumeToMl[root.calcVolumeUnit] || 1
    var volMl = vol * factor
    var res = Calc.alcoholDilution(s, volMl, t)
    if (res.valid) {
      var unitLabel = root.calcVolumeLabel(root.calcVolumeUnit)
      root.calcError = ""
      root.calcInfo = res.info || ""
      // Convert results back from mL to the selected unit
      root.calcWater = Units.formatValue(res.water / factor) + " " + unitLabel
      root.calcTotal = Units.formatValue(res.total / factor) + " " + unitLabel
    } else {
      root.calcWater = ""
      root.calcTotal = ""
      root.calcInfo = ""
      root.calcError = res.error || "Cannot compute."
    }
    root.textsChanged()
  }

  // ---- Fuel cost math ------------------------------------------------------

  // Distance conversion factors to km
  readonly property var fuelDistToKm: ({
    "km": 1,
    "mi": 1.609344
  })

  // Distance conversion factors to miles
  readonly property var fuelDistToMi: ({
    "km": 0.621371192237334,
    "mi": 1
  })

  function setFuelDistUnit(v) {
    root.fuelDistUnit = v
    root.persist("fuelDistUnit", v)
    root.fuelCompute()
  }

  function setFuelUnitSystem(v) {
    if (v === root.fuelUnitSystem) return
    root.fuelUnitSystem = v
    root.persist("fuelSystem", v)
    // The same number means something completely different in mpg /
    // per-gallon than in L/100 km / per-liter. Clear consumption and price so
    // a stale metric value is never silently computed as a US one (and vice
    // versa); the label change already hints the user to re-enter them.
    root.fuelConsumption = ""
    root.fuelPrice = ""
    root.fuelUsed = ""
    root.fuelCostResult = ""
    root.fuelError = ""
    root.fuelCompute()
  }

  function fuelCompute() {
    var d = Units.parseValue(root.fuelDistance)
    var c = Units.parseValue(root.fuelConsumption)
    var p = Units.parseValue(root.fuelPrice)
    if (isNaN(d) || isNaN(c) || isNaN(p)) {
      root.fuelUsed = ""
      root.fuelCostResult = ""
      var empty = root.fuelDistance === "" && root.fuelConsumption === "" && root.fuelPrice === ""
      root.fuelError = empty ? "" : "Please enter valid numbers for distance, consumption and price."
      root.textsChanged()
      return
    }
    var res, unitLabel
    if (root.fuelUnitSystem === "us") {
      var distMi = d * (root.fuelDistToMi[root.fuelDistUnit] || 1)
      res = Calc.fuelCostUs(distMi, c, p)
      unitLabel = "gal"
    } else {
      var distKm = d * (root.fuelDistToKm[root.fuelDistUnit] || 1)
      res = Calc.fuelCost(distKm, c, p)
      unitLabel = "L"
    }
    if (res.valid) {
      root.fuelError = ""
      root.fuelUsed = Units.formatValue(res.fuel) + " " + unitLabel
      root.fuelCostResult = Units.formatValue(Math.round(res.cost * 100) / 100)
    } else {
      root.fuelUsed = ""
      root.fuelCostResult = ""
      root.fuelError = res.error || "Cannot compute."
    }
    root.textsChanged()
  }

  // ---- Calculator reset -------------------------------------------------------

  function resetCalc() {
    switch (root.currentCalc) {
      case "alcohol":
        root.calcStrength = ""
        root.calcVolume = ""
        root.calcTarget = ""
        root.calcWater = ""
        root.calcTotal = ""
        root.calcInfo = ""
        root.calcError = ""
        break
      case "fuel":
        root.fuelDistance = ""
        root.fuelConsumption = ""
        root.fuelPrice = ""
        root.fuelUsed = ""
        root.fuelCostResult = ""
        root.fuelError = ""
        break
      case "electricity":
        root.elecAppliance = "custom"
        root.elecPower = ""
        root.elecTime = ""
        root.elecPrice = ""
        root.elecSpans = []
        root.elecCostDay = ""
        root.elecCostYear = ""
        root.elecError = ""
        break
    }
    root.textsChanged()
    root.resetDone()
  }

  // ---- Electricity cost math -----------------------------------------------

  function setElecAppliance(v) {
    root.elecAppliance = v
    root.persist("elecAppliance", v)
    var a = Units.electricAppliance(v)
    if (a && a.watts > 0) {
      root.elecPower = String(a.watts)
      root.elecPowerUnit = "W"
    }
    root.elecCompute()
  }

  function setElecPowerUnit(v) {
    root.elecPowerUnit = v
    root.persist("elecPowerUnit", v)
    root.elecCompute()
  }

  function setElecTimeUnit(v) {
    root.elecTimeUnit = v
    root.persist("elecTimeUnit", v)
    root.elecCompute()
  }

  function setElecDays(v) {
    root.elecDays = v
    root.persist("elecDays", v)
    root.elecCompute()
  }

  function setElecCurrency(v) {
    root.elecCurrency = v
    root.persist("elecCurrency", v)
    root.elecCompute()
  }

  function fmtNum(v) {
    if (v === null || typeof v !== "number" || isNaN(v) || !isFinite(v)) return ""
    return Units.formatValue(Math.round(v * 100) / 100)
  }

  function elecCompute() {
    var w = Units.parseValue(root.elecPower)
    var t = Units.parseValue(root.elecTime)
    var d = Units.parseValue(root.elecDays)
    var p = Units.parseValue(root.elecPrice)
    var watts = root.elecPowerUnit === "kW" ? w * 1000 : w
    var hours = root.elecTimeUnit === "minutes" ? t / 60 : t
    root.elecSpans = []
    root.elecCostDay = ""
    root.elecCostYear = ""
    var ready = root.elecPower !== "" && root.elecTime !== "" && root.elecPrice !== ""
    if (isNaN(watts) || isNaN(hours) || isNaN(d) || isNaN(p)) {
      root.elecError = ready ? "Please enter valid numbers for power, time, days and price." : ""
      root.textsChanged()
      return
    }
    var res = Calc.electricityCost(watts, hours, d, p)
    if (res.valid) {
      root.elecError = ""
      var cur = root.elecCurrency + " "
      root.elecCostDay = cur + root.fmtNum(res.spans.day.cost)
      root.elecCostYear = cur + root.fmtNum(res.spans.year.cost)
      root.elecSpans = [
        { label: "Per day", use: Units.formatValue(res.spans.day.use) + " kWh", cost: cur + root.fmtNum(res.spans.day.cost) },
        { label: "Per week", use: Units.formatValue(res.spans.week.use) + " kWh", cost: cur + root.fmtNum(res.spans.week.cost) },
        { label: "Per month", use: Units.formatValue(res.spans.month.use) + " kWh", cost: cur + root.fmtNum(res.spans.month.cost) },
        { label: "Per year", use: Units.formatValue(res.spans.year.use) + " kWh", cost: cur + root.fmtNum(res.spans.year.cost) }
      ]
    } else {
      root.elecError = res.error || "Cannot compute."
    }
    root.textsChanged()
  }

  // ---- Panel plumbing -------------------------------------------------------

  function switchPanel(direction) {
    if (root.bar && typeof root.bar.switchPanelFrom === "function")
      return root.bar.switchPanelFrom(root.barIdentity, direction)
    return false
  }

  KeyboardPanel {
    id: panel
    anchorItem: root.anchorItem
    owner: root.barIdentity
    bar: root.bar
    open: root.opened
    centerOnBar: false
    focusTarget: keyCatcher
    contentWidth: panel.fittedContentWidth(Style.space(380))
    contentHeight: panel.fittedContentHeight(contentColumn.implicitHeight)

    PanelKeyCatcher {
      id: keyCatcher
      anchors.fill: parent
      blocked: convView.editing || calcView.editing

      onCloseRequested: root.close()
      onTabRequested: function(direction) { root.switchPanel(direction) }

      Column {
        id: contentColumn
        width: parent.width
        spacing: Style.spacing.panelGap

        // ---- Header: mode switch ------------------------------------------
        Item {
          id: headerRow
          width: parent.width
          height: Math.max(convModeButton.height, calcModeButton.height)

          Row {
            spacing: Style.spacing.md

            Button {
              id: convModeButton
              text: "Converters"
              fontSize: Style.font.bodySmall
              selected: root.mode === "conv"
              tooltipText: "Show the converters"
              foreground: root.textColor
              accent: root.accentColor
              onClicked: root.setMode("conv")
            }

            Button {
              id: calcModeButton
              text: "Calculators"
              fontSize: Style.font.bodySmall
              selected: root.mode === "calc"
              tooltipText: "Show the calculators"
              foreground: root.textColor
              accent: root.accentColor
              onClicked: root.setMode("calc")
            }
          }
        }

        // ---- Converter / calculator selector strip --------------------------
        Flickable {
          id: strip
          width: parent.width
          height: Math.min(stripFlow.implicitHeight + Style.space(4), Style.space(120))
          contentWidth: width
          contentHeight: stripFlow.implicitHeight
          clip: true
          boundsBehavior: Flickable.StopAtBounds
          flickableDirection: Flickable.VerticalFlick

          Flow {
            id: stripFlow
            width: parent.width
            spacing: Style.spacing.sm

            Repeater {
              model: root.stripModel

              delegate: Button {
                required property string modelData

                height: Style.space(28)
                text: root.stripIsCalc
                  ? Units.calculator(modelData).label
                  : Units.category(modelData).label
                fontSize: Style.font.bodySmall
                horizontalPadding: Style.spacing.md
                selected: root.stripIsCalc
                  ? (modelData === root.currentCalc)
                  : (modelData === root.currentCategory)
                foreground: root.textColor
                accent: root.accentColor
                onClicked: root.stripIsCalc
                  ? root.setCalc(modelData)
                  : root.setCategory(modelData)
              }
            }
          }
        }

        PanelSeparator {
          width: parent.width
          foreground: root.textColor
        }

        // ---- Bodies ---------------------------------------------------------
        ConverterView {
          id: convView
          ctl: root
        }

        CalculatorView {
          id: calcView
          ctl: root
        }
      }
    }
  }
}