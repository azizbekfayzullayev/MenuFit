-- Run in the Studio Command Bar while the MenuFit demo place is open in Edit mode.
-- Creates or reselects a local sample LocalizationTable for a translated scan.
local service = game:GetService("LocalizationService")
local name = "MenuFitSample"
local tbl = service:FindFirstChild(name)
if not tbl then
    tbl = Instance.new("LocalizationTable")
    tbl.Name = name
    tbl.SourceLocaleId = "en-us"
    tbl:SetEntries({{Key="inventory_title", Source="Inventory", Context="", Example="Demo only",
        Values={de="Gesamtes Inventar und ausgerüstete Gegenstände anzeigen"}}})
    tbl.Parent = service
end
game:GetService("Selection"):Set({tbl})
