// Pure math for the calculator section of the Unit Converter plugin.
// Qt-free so it can be unit tested under node.

// ---- Alcohol dilution ----------------------------------------------------
//
// Diluting a volume of spirit at `strength`% ABV to a lower `target`% ABV:
//   strength * volume == target * totalVolume
//   water = totalVolume - volume
//
// Returns { water, total, valid, error } where water/total are in the same
// unit as the input volume.

function alcoholDilution(strength, volume, target) {
  if (!isFinite(strength) || str(strength) === "") return err("Enter a strength percentage.")
  if (!isFinite(volume) || volume <= 0) return err("Enter a volume greater than 0.")
  if (!isFinite(target) || target <= 0) return err("Enter a target percentage.")
  if (target >= strength) {
    if (target === strength) {
      return { water: 0, total: volume, valid: true, info: "Already at the target percentage — no water needed." }
    }
    return err("Target percentage must be lower than the current strength.")
  }
  if (strength <= 0) return err("Strength must be greater than 0%.")
  if (strength > 100 || target > 100) return err("Percentages must be between 0 and 100.")

  var total = strength * volume / target
  if (!isFinite(total)) return err("Cannot compute a final volume for this target.")
  return { water: total - volume, total: total, valid: true }
}

function str(v) {
  return v === null || v === undefined ? "" : String(v).trim()
}

function err(message) {
  return { valid: false, error: message }
}

// ---- Fuel cost ----------------------------------------------------------
//
// Cost of a car trip from a distance (already in km), fuel consumption in
// liters per 100 km, and the fuel price per liter:
//   fuel  = distance / 100 * consumption
//   cost  = fuel * pricePerLiter
//
// Returns { fuel (in liters), cost, valid, error }.

function fuelCost(distanceKm, consumption, pricePerLiter) {
  if (!isFinite(distanceKm) || distanceKm <= 0) return err("Enter a distance greater than 0.")
  if (!isFinite(consumption) || consumption <= 0) return err("Enter a fuel consumption greater than 0.")
  if (!isFinite(pricePerLiter) || pricePerLiter <= 0) return err("Enter a fuel price greater than 0.")
  var fuel = distanceKm / 100 * consumption
  var cost = fuel * pricePerLiter
  return { fuel: fuel, cost: cost, valid: true }
}

// ---- Fuel cost (miles per gallon) ---------------------------------------
//
// US/Imperial variant: distance in miles, consumption in miles per gallon,
// fuel price per gallon:
//   fuel = distanceMi / mpg
//   cost = fuel * pricePerGallon
//
// Returns { fuel (in gallons), cost, valid, error }.

function fuelCostUs(distanceMi, mpg, pricePerGallon) {
  if (!isFinite(distanceMi) || distanceMi <= 0) return err("Enter a distance greater than 0.")
  if (!isFinite(mpg) || mpg <= 0) return err("Enter a fuel consumption greater than 0.")
  if (!isFinite(pricePerGallon) || pricePerGallon <= 0) return err("Enter a fuel price greater than 0.")
  var fuel = distanceMi / mpg
  var cost = fuel * pricePerGallon
  return { fuel: fuel, cost: cost, valid: true }
}

// ---- Electricity cost ----------------------------------------------------
//
// Cost of running an appliance from its power (watts), hours used per day,
// days used per week and the electricity price per kWh:
//   kwhPerDay = watts * hoursPerDay / 1000
//   costPerDay = kwhPerDay * pricePerKwh
//
// Usage and cost are scaled to day/week/month/year (month = 1/12 of a year,
// year = 365 days scaled by days per week). Returns
// { valid, error, spans: { day/week/month/year: { use, cost } } } with use in
// kWh and cost in the price's currency unit.

function electricityCost(powerWatts, hoursPerDay, daysPerWeek, pricePerKwh) {
  if (!isFinite(powerWatts) || powerWatts <= 0) return { valid: false, error: "Enter a power greater than 0." }
  if (!isFinite(hoursPerDay) || hoursPerDay <= 0) return { valid: false, error: "Enter a usage time greater than 0." }
  if (!isFinite(daysPerWeek) || daysPerWeek < 1 || daysPerWeek > 7) return { valid: false, error: "Days per week must be between 1 and 7." }
  if (!isFinite(pricePerKwh) || pricePerKwh < 0) return { valid: false, error: "Enter a price per kWh greater than or equal to 0." }

  var kwhDay = powerWatts * hoursPerDay / 1000
  var costDay = kwhDay * pricePerKwh
  var days = {
    day: 1,
    week: daysPerWeek,
    month: 365 / 12 * daysPerWeek / 7,
    year: 365 * daysPerWeek / 7
  }
  var spans = {}
  for (var key in days) {
    spans[key] = { use: kwhDay * days[key], cost: costDay * days[key] }
  }
  return { valid: true, spans: spans }
}

if (typeof module !== "undefined") {
  module.exports = {
    alcoholDilution: alcoholDilution,
    fuelCost: fuelCost,
    fuelCostUs: fuelCostUs,
    electricityCost: electricityCost
  }
}