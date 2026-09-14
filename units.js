// Pure unit data and conversion math for the Unit Converter plugin.
// Locale- and Qt-free so it can be unit tested under node; the QML only
// labels the categories and units.

// ---- Units ---------------------------------------------------------------
//
// Each unit is `{ key, label, abbr, factor }` relative to the category's base
// unit, except temperature which keeps `{ key, label, abbr, toBase(v),
// fromBase(v) }`. `abbr` is the short form shown in the unit dropdowns.

var CATEGORIES = {
  area: {
    id: "area",
    label: "Area",
    defaultFrom: "square-meter",
    defaultTo: "square-foot",
    units: [
      { key: "square-millimeter", label: "square millimeter", abbr: "mm²", factor: 1e-6 },
      { key: "square-centimeter", label: "square centimeter", abbr: "cm²", factor: 1e-4 },
      { key: "square-meter", label: "square meter", abbr: "m²", factor: 1 },
      { key: "hectare", label: "hectare", abbr: "ha", factor: 10000 },
      { key: "square-kilometer", label: "square kilometer", abbr: "km²", factor: 1e6 },
      { key: "square-inch", label: "square inch", abbr: "in²", factor: 0.00064516 },
      { key: "square-foot", label: "square foot", abbr: "ft²", factor: 0.09290304 },
      { key: "square-yard", label: "square yard", abbr: "yd²", factor: 0.83612736 },
      { key: "acre", label: "acre", abbr: "ac", factor: 4046.8564224 },
      { key: "square-mile", label: "square mile", abbr: "mi²", factor: 2589988.110336 }
    ]
  },
  current: {
    id: "current",
    label: "Electric Current",
    defaultFrom: "ampere",
    defaultTo: "milliampere",
    units: [
      { key: "nanoampere", label: "nanoampere", abbr: "nA", factor: 1e-9 },
      { key: "microampere", label: "microampere", abbr: "µA", factor: 1e-6 },
      { key: "milliampere", label: "milliampere", abbr: "mA", factor: 1e-3 },
      { key: "ampere", label: "ampere", abbr: "A", factor: 1 },
      { key: "kiloampere", label: "kiloampere", abbr: "kA", factor: 1e3 },
      { key: "abampere", label: "abampere / biot", abbr: "Ba", factor: 10 },
      { key: "statampere", label: "statampere", abbr: "statA", factor: 3.3356409519815207e-10 }
    ]
  },
  force: {
    id: "force",
    label: "Force",
    defaultFrom: "newton",
    defaultTo: "kilogram-force",
    units: [
      { key: "millinewton", label: "millinewton", abbr: "mN", factor: 1e-3 },
      { key: "newton", label: "newton", abbr: "N", factor: 1 },
      { key: "kilonewton", label: "kilonewton", abbr: "kN", factor: 1e3 },
      { key: "kilogram-force", label: "kilogram-force", abbr: "kgf", factor: 9.80665 },
      { key: "gram-force", label: "gram-force", abbr: "gf", factor: 0.00980665 },
      { key: "dyne", label: "dyne", abbr: "dyn", factor: 1e-5 },
      { key: "pound-force", label: "pound-force", abbr: "lbf", factor: 4.4482216152605 },
      { key: "ounce-force", label: "ounce-force", abbr: "ozf", factor: 0.278013851 },
      { key: "poundal", label: "poundal", abbr: "pdl", factor: 0.138254954376 },
      { key: "kip", label: "kip", abbr: "kip", factor: 4448.2216152605 },
      { key: "ton-force", label: "ton-force (metric)", abbr: "tf", factor: 9806.65 }
    ]
  },
  length: {
    id: "length",
    label: "Length",
    defaultFrom: "meter",
    defaultTo: "foot",
    units: [
      { key: "nanometer", label: "nanometer", abbr: "nm", factor: 1e-9 },
      { key: "micrometer", label: "micrometer", abbr: "µm", factor: 1e-6 },
      { key: "millimeter", label: "millimeter", abbr: "mm", factor: 0.001 },
      { key: "centimeter", label: "centimeter", abbr: "cm", factor: 0.01 },
      { key: "meter", label: "meter", abbr: "m", factor: 1 },
      { key: "kilometer", label: "kilometer", abbr: "km", factor: 1000 },
      { key: "mil", label: "mil", abbr: "mil", factor: 2.54e-5 },
      { key: "inch", label: "inch", abbr: "in", factor: 0.0254 },
      { key: "foot", label: "foot", abbr: "ft", factor: 0.3048 },
      { key: "yard", label: "yard", abbr: "yd", factor: 0.9144 },
      { key: "mile", label: "mile", abbr: "mi", factor: 1609.344 },
      { key: "nautical-mile", label: "nautical mile", abbr: "nmi", factor: 1852 }
    ]
  },
  power: {
    id: "power",
    label: "Power",
    defaultFrom: "watt",
    defaultTo: "kilowatt",
    units: [
      { key: "milliwatt", label: "milliwatt", abbr: "mW", factor: 1e-3 },
      { key: "watt", label: "watt", abbr: "W", factor: 1 },
      { key: "kilowatt", label: "kilowatt", abbr: "kW", factor: 1e3 },
      { key: "megawatt", label: "megawatt", abbr: "MW", factor: 1e6 },
      { key: "gigawatt", label: "gigawatt", abbr: "GW", factor: 1e9 },
      { key: "horsepower-metric", label: "horsepower (metric)", abbr: "hp (M)", factor: 735.49875 },
      { key: "horsepower-imperial", label: "horsepower (imperial)", abbr: "hp (I)", factor: 745.6998715822702 },
      { key: "btu-hour", label: "BTU per hour", abbr: "BTU/h", factor: 0.2930710701722 },
      { key: "calorie-second", label: "calorie per second", abbr: "cal/s", factor: 4.1868 },
      { key: "kilocalorie-hour", label: "kilocalorie per hour", abbr: "kcal/h", factor: 1.163 },
      { key: "foot-pound-second", label: "foot-pound per second", abbr: "ft·lbf/s", factor: 1.3558179483314004 }
    ]
  },
  speed: {
    id: "speed",
    label: "Speed",
    defaultFrom: "kilometer-hour",
    defaultTo: "mile-hour",
    units: [
      { key: "meter-second", label: "meter per second", abbr: "m/s", factor: 1 },
      { key: "kilometer-hour", label: "kilometer per hour", abbr: "km/h", factor: 5 / 18 },
      { key: "mile-hour", label: "mile per hour", abbr: "mph", factor: 0.44704 },
      { key: "foot-second", label: "foot per second", abbr: "ft/s", factor: 0.3048 },
      { key: "knot", label: "knot", abbr: "kn", factor: 1852 / 3600 }
    ]
  },
  temperature: {
    id: "temperature",
    label: "Temperature",
    defaultFrom: "celsius",
    defaultTo: "fahrenheit",
    units: [
      { key: "celsius", label: "Celsius", abbr: "°C", toBase: function(v) { return v }, fromBase: function(v) { return v } },
      { key: "fahrenheit", label: "Fahrenheit", abbr: "°F", toBase: function(v) { return (v - 32) * 5 / 9 }, fromBase: function(v) { return v * 9 / 5 + 32 } },
      { key: "kelvin", label: "Kelvin", abbr: "K", toBase: function(v) { return v - 273.15 }, fromBase: function(v) { return v + 273.15 } },
      { key: "rankine", label: "Rankine", abbr: "°R", toBase: function(v) { return (v - 491.67) * 5 / 9 }, fromBase: function(v) { return v * 9 / 5 + 491.67 } },
      { key: "reaumur", label: "Réaumur", abbr: "°Ré", toBase: function(v) { return v * 5 / 4 }, fromBase: function(v) { return v * 4 / 5 } }
    ]
  },
  time: {
    id: "time",
    label: "Time",
    defaultFrom: "minute",
    defaultTo: "hour",
    units: [
      { key: "nanosecond", label: "nanosecond", abbr: "ns", factor: 1e-9 },
      { key: "microsecond", label: "microsecond", abbr: "µs", factor: 1e-6 },
      { key: "millisecond", label: "millisecond", abbr: "ms", factor: 1e-3 },
      { key: "second", label: "second", abbr: "s", factor: 1 },
      { key: "minute", label: "minute", abbr: "min", factor: 60 },
      { key: "hour", label: "hour", abbr: "h", factor: 3600 },
      { key: "day", label: "day", abbr: "d", factor: 86400 },
      { key: "week", label: "week", abbr: "wk", factor: 604800 },
      { key: "month", label: "month (30.44 d)", abbr: "mo", factor: 2629800 },
      { key: "year", label: "year (365.25 d)", abbr: "yr", factor: 31557600 }
    ]
  },
  volume: {
    id: "volume",
    label: "Volume",
    defaultFrom: "liter",
    defaultTo: "gallon-us",
    units: [
      { key: "milliliter", label: "milliliter", abbr: "mL", factor: 0.001 },
      { key: "liter", label: "liter", abbr: "L", factor: 1 },
      { key: "cubic-centimeter", label: "cubic centimeter", abbr: "cc", factor: 0.001 },
      { key: "cubic-meter", label: "cubic meter", abbr: "m³", factor: 1000 },
      { key: "cubic-inch", label: "cubic inch", abbr: "in³", factor: 0.016387064 },
      { key: "cubic-foot", label: "cubic foot", abbr: "ft³", factor: 28.316846592 },
      { key: "teaspoon-us", label: "teaspoon (US)", abbr: "tsp", factor: 0.00492892159375 },
      { key: "tablespoon-us", label: "tablespoon (US)", abbr: "tbsp", factor: 0.01478676478125 },
      { key: "fluid-ounce-us", label: "fluid ounce (US)", abbr: "fl oz", factor: 0.0295735295625 },
      { key: "cup-us", label: "cup (US)", abbr: "cup", factor: 0.2365882365 },
      { key: "pint-us", label: "pint (US)", abbr: "pt", factor: 0.473176473 },
      { key: "quart-us", label: "quart (US)", abbr: "qt", factor: 0.946352946 },
      { key: "gallon-us", label: "gallon (US)", abbr: "gal", factor: 3.785411784 },
      { key: "fluid-ounce-uk", label: "fluid ounce (UK)", abbr: "fl oz (UK)", factor: 0.0284130625 },
      { key: "pint-uk", label: "pint (UK)", abbr: "pt (UK)", factor: 0.56826125 },
      { key: "quart-uk", label: "quart (UK)", abbr: "qt (UK)", factor: 1.1365225 },
      { key: "gallon-uk", label: "gallon (UK)", abbr: "gal (UK)", factor: 4.54609 }
    ]
  },
  weight: {
    id: "weight",
    label: "Weight / Mass",
    defaultFrom: "kilogram",
    defaultTo: "pound",
    units: [
      { key: "microgram", label: "microgram", abbr: "µg", factor: 1e-9 },
      { key: "milligram", label: "milligram", abbr: "mg", factor: 1e-6 },
      { key: "gram", label: "gram", abbr: "g", factor: 1e-3 },
      { key: "kilogram", label: "kilogram", abbr: "kg", factor: 1 },
      { key: "tonne", label: "tonne (metric)", abbr: "t", factor: 1000 },
      { key: "carat", label: "carat", abbr: "ct", factor: 0.0002 },
      { key: "ounce", label: "ounce (avoirdupois)", abbr: "oz", factor: 0.028349523125 },
      { key: "pound", label: "pound (avoirdupois)", abbr: "lb", factor: 0.45359237 },
      { key: "stone", label: "stone", abbr: "st", factor: 6.35029318 },
      { key: "troy-ounce", label: "troy ounce", abbr: "oz t", factor: 0.0311034768 },
      { key: "short-ton", label: "short ton (US)", abbr: "ton (US)", factor: 907.18474 },
      { key: "long-ton", label: "long ton (UK)", abbr: "ton (UK)", factor: 1016.0469088 }
    ]
  }
}

var CALCULATORS = [
  { id: "alcohol", label: "Alcohol" },
  { id: "electricity", label: "Electricity Cost" },
  { id: "fuel", label: "Fuel Cost" }
]

// Approximate wattages for common household appliances, used by the
// Electricity Cost calculator to pre-fill the power field. Estimates only.
var ELECTRIC_APPLIANCES = [
  { id: "custom", label: "Define your own", watts: 0 },
  { id: "phone", label: "Phone charger", watts: 10 },
  { id: "fan", label: "Fan", watts: 60 },
  { id: "laptop", label: "Laptop", watts: 60 },
  { id: "desktop", label: "Desktop computer", watts: 150 },
  { id: "tv", label: "Television 55\"", watts: 150 },
  { id: "fridge", label: "Fridge freezer", watts: 200 },
  { id: "slow-cooker", label: "Slow cooker", watts: 200 },
  { id: "washer", label: "Clothes washer", watts: 500 },
  { id: "vacuum", label: "Vacuum cleaner", watts: 800 },
  { id: "microwave", label: "Microwave", watts: 1000 },
  { id: "toaster", label: "Toaster", watts: 1200 },
  { id: "iron", label: "Iron", watts: 1200 },
  { id: "ac-window", label: "Air conditioner (window unit)", watts: 1200 },
  { id: "air-fryer", label: "Air fryer", watts: 1500 },
  { id: "heater", label: "Electric heater", watts: 1500 },
  { id: "hair-dryer", label: "Hair dryer", watts: 1500 },
  { id: "kettle", label: "Kettle", watts: 2200 },
  { id: "oven", label: "Oven", watts: 2200 },
  { id: "dryer", label: "Clothes dryer", watts: 3000 },
  { id: "ev-charger", label: "Electric vehicle charger", watts: 7000 }
]

// ---- Lookup helpers ------------------------------------------------------

function category(id) {
  return CATEGORIES[id] || null
}

function calculator(id) {
  for (var i = 0; i < CALCULATORS.length; i++) {
    if (CALCULATORS[i].id === id) return CALCULATORS[i]
  }
  return null
}

function electricAppliance(id) {
  for (var i = 0; i < ELECTRIC_APPLIANCES.length; i++) {
    if (ELECTRIC_APPLIANCES[i].id === id) return ELECTRIC_APPLIANCES[i]
  }
  return null
}

function unit(categoryId, unitKey) {
  var cat = category(categoryId)
  if (!cat) return null
  for (var i = 0; i < cat.units.length; i++) {
    if (cat.units[i].key === unitKey) return cat.units[i]
  }
  return null
}

function unitAbbr(categoryId, unitKey) {
  var u = unit(categoryId, unitKey)
  return u ? u.abbr : ""
}

// Natural order of category ids for the selector strip.
function categoryOrder() {
  return Object.keys(CATEGORIES)
}

// Array of { value, label } options for a category's unit dropdown.
function unitOptions(categoryId) {
  var cat = category(categoryId)
  if (!cat) return []
  return cat.units.map(function(u) { return { value: u.key, label: u.label + " (" + u.abbr + ")" } })
}

// ---- Conversion ----------------------------------------------------------

function toBase(categoryId, unitKey, value) {
  var u = unit(categoryId, unitKey)
  if (!u) return NaN
  return u.toBase ? u.toBase(value) : value * u.factor
}

function fromBase(categoryId, unitKey, baseValue) {
  var u = unit(categoryId, unitKey)
  if (!u) return NaN
  return u.fromBase ? u.fromBase(baseValue) : baseValue / u.factor
}

// Converts `value` from `fromUnit` to `toUnit` inside `categoryId`.
function convert(categoryId, fromUnit, toUnit, value) {
  if (typeof value !== "number" || isNaN(value)) return NaN
  var base = toBase(categoryId, fromUnit, value)
  return fromBase(categoryId, toUnit, base)
}

// ---- Number input + formatting ------------------------------------------

// Accepts "1.5", "1,5" (comma as decimal separator) and "1 500" (space as
// thousands separator). Note a comma always means decimals, so "1,000" is
// read as 1 not 1000.
function parseValue(text) {
  if (text === null || typeof text !== "string") return NaN
  var t = String(text).trim().replace(/\s+/g, "").replace(/,/g, ".")
  if (t === "" || t === "-" || t === "." || t === "-.") return NaN
  var v = Number(t)
  return isFinite(v) ? v : NaN
}

function stripMantissa(m) {
  if (m.indexOf(".") === -1) return m
  m = m.replace(/\.?0+$/, "")
  return m === "-0" ? "0" : m
}

function stripTrailingZeros(s) {
  if (s.indexOf("e") !== -1 || s.indexOf("E") !== -1) {
    var parts = s.toUpperCase().split("E")
    return stripMantissa(parts[0]) + "e" + parts[1]
  }
  return stripMantissa(s)
}

// Renders a number with up to 12 significant digits and no float noise
// (0.30000000000000004 -> "0.3"). Falls back to exponential for very large
// or very small magnitudes.
function formatValue(v) {
  if (v === null || typeof v !== "number" || isNaN(v)) return ""
  if (!isFinite(v)) return v > 0 ? "∞" : "-∞"
  if (v === 0) return "0"
  var abs = Math.abs(v)
  var s
  if (abs >= 1e15 || abs < 1e-9) s = v.toExponential(10)
  else s = v.toPrecision(12)
  return stripTrailingZeros(s)
}

// ---- Alias make the pure functions reachable from QML and node -----------

if (typeof module !== "undefined") {
  module.exports = {
    CATEGORIES: CATEGORIES,
    CALCULATORS: CALCULATORS,
    ELECTRIC_APPLIANCES: ELECTRIC_APPLIANCES,
    category: category,
    calculator: calculator,
    electricAppliance: electricAppliance,
    unit: unit,
    unitAbbr: unitAbbr,
    unitOptions: unitOptions,
    categoryOrder: categoryOrder,
    toBase: toBase,
    fromBase: fromBase,
    convert: convert,
    parseValue: parseValue,
    formatValue: formatValue
  }
}