assert(loadfile("src/MenuFit.lua"))
local Fit = dofile("src/Fit.lua")
assert(Fit.axis(360, 0.25, -10) == 80)
assert(Fit.axis(20, 0, -10) == 0)
assert(Fit.classify(0, 30, 20, 15, true) == "unmeasurable")
assert(Fit.classify(80, 30, 85, 14, true) == "overflow")
assert(Fit.classify(80, 15, 20, 17, true) == "overflow")
assert(Fit.classify(100, 30, 80, 15, true) == "width risk")
assert(Fit.classify(100, 30, 80, 15, false) == "fit")
assert(Fit.classify(100, 30, 101, 15, false) == "fit")
assert(Fit.classify(100, 30, 60, 15, true) == "fit")
assert(Fit.classify(100, 0, 10, 10, true) == "unmeasurable")
assert(Fit.inset(360, {Scale=0.1, Offset=12}, {Scale=0.05, Offset=8}) == 286)
assert(Fit.inset(100, {Scale=0.1, Offset=2}, {Scale=0.05, Offset=3}) == 80)
assert(Fit.inset(20, {Scale=0, Offset=12}, {Scale=0, Offset=13}) == 0)
assert(Fit.inset(50, {Scale=0, Offset=-10}, {Scale=0, Offset=5}) == 55)
print("Plugin syntax and geometry/classification assertions passed.")
local map = Fit.translations({
    {Source="Buy", Values={de="Kaufen", fr="Acheter"}},
    {Source="Back", Values={de="Zurück"}},
    {Source="Back", Context="Shop", Values={de="Anderes"}},
    {Source="Next", Context="Shop", Values={de="Weiter"}},
    {Source="Coins", Values={de="{count} Münzen", fr=""}},
    {Source="Notes", Values={de="Zeile eins\nZeile zwei", [1]="ignored"}},
})
assert(#map.Buy == 2 and map.Buy[1][2] == "Kaufen")
assert(map.Back == nil and map.Next == nil and #map.Coins == 0)
assert(map.Notes ~= nil and #map.Notes == 0)
assert(next(Fit.translations(nil)) == nil)
print("Locale lookup, duplicate, context and placeholder cases passed.")
