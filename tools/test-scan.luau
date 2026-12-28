-- Run after building with: lune run tools/test-scan.luau
local fs = require("@lune/fs")
local luau = require("@lune/luau")
local roblox = require("@lune/roblox")

local place = roblox.deserializePlace(fs.readFile("dist/MenuFit-Demo.rbxlx"))
local scripts = roblox.deserializeModel(fs.readFile("dist/MenuFit.rbxmx"))
local script = scripts[1]
local function source(path)
    return (fs.readFile(path):gsub("\r\n", "\n"))
end
assert(#scripts == 1 and script.ClassName == "Script" and script.Name == "MenuFit")
assert(script.Fit.ClassName == "ModuleScript" and #script:GetChildren() == 1)
assert(script.Source == source("src/MenuFit.lua") and script.Fit.Source == source("src/Fit.lua"))

local starterGui = place:GetService("StarterGui")
local inventoryTitle = starterGui.Inventory.Title
local buy = starterGui.Shop.Buy
assert(#starterGui:GetChildren() == 3 and #starterGui:GetDescendants() == 9)
assert(inventoryTitle.Text == "Inventory" and inventoryTitle.Size.X.Offset == 220)
assert(buy.Size.X.Offset == 35)
assert(starterGui.Settings.Wrapped.TextWrapped and not starterGui.Inventory.Hidden.Visible)

-- Lune supplies the deserialized UI tree and Roblox data types. Stand in for
-- the Studio event, selection, localization table, and text measurement APIs.
local function signal()
    local callback
    return {
        Connect = function(_, handler) callback = handler end,
        Fire = function() callback() end,
    }
end

local widgetObjects = {}
local function newWidgetObject(class)
    local object = {Activated = signal(), AbsoluteSize = roblox.Vector2.new(400, 48)}
    local propertySignals = {}
    function object:IsA(name) return class == name end
    function object:Destroy() self.Parent = nil end
    function object:GetPropertyChangedSignal(property)
        if not propertySignals[property] then propertySignals[property] = signal() end
        return propertySignals[property]
    end
    function object:GetChildren()
        local children = {}
        for _, child in ipairs(widgetObjects) do
            if child.Parent == self then table.insert(children, child) end
        end
        return children
    end
    table.insert(widgetObjects, object)
    return object
end

local widget = newWidgetObject("DockWidgetPluginGui")
local button = {Click = signal()}
local plugin = {}
function plugin:CreateDockWidgetPluginGuiAsync() return widget end
function plugin:CreateToolbar()
    return {CreateButton = function() return button end}
end

local selected = {}
local selection = {
    Get = function() return selected end,
    Set = function(_, instances) selected = instances end,
}
local entriesByTable = {}
roblox.implementMethod("LocalizationTable", "SetEntries", function(instance, entries)
    entriesByTable[instance] = entries
end)
roblox.implementMethod("LocalizationTable", "GetEntries", function(instance)
    return entriesByTable[instance] or {}
end)

local function asStudioText(node)
    -- Lune exposes FontFace but cannot read the legacy Font alias.
    local proxy = {Instance = node}
    function proxy:IsA(class) return node:IsA(class) end
    function proxy:GetChildren() return node:GetChildren() end
    function proxy:FindFirstChildWhichIsA(class) return node:FindFirstChildWhichIsA(class) end
    function proxy:GetFullName() return node:GetFullName() end
    function proxy:IsDescendantOf() return node:IsDescendantOf(starterGui) end
    return setmetatable(proxy, {__index = function(_, key)
        if key == "Font" then
            assert(node.FontFace.Family == "rbxasset://fonts/families/SourceSansPro.json")
            return roblox.Enum.Font.SourceSans
        end
        return node[key]
    end})
end

local services = {
    Selection = selection,
    StarterGui = {GetDescendants = function()
        local nodes = starterGui:GetDescendants()
        for index, node in ipairs(nodes) do
            if node:IsA("TextLabel") or node:IsA("TextButton") then nodes[index] = asStudioText(node) end
        end
        return nodes
    end},
}
local game = {GetService = function(_, name) return services[name] or place:GetService(name) end}
local function run(code, environment)
    return luau.load(code, {environment = environment, injectGlobals = true})()
end
run(fs.readFile("tools/demo-table.lua"), {game = game, Instance = roblox.Instance})
local sample = selected[1]
local sampleEntries = sample:GetEntries()
assert(sample.Name == "MenuFitSample" and #sampleEntries == 1)
assert(sampleEntries[1].Source == "Inventory" and #sampleEntries[1].Values.de > 40)

-- Fixed synthetic bounds exercise scanner decisions independently of the renderer.
local widths = {
    ["Purchase all upgrades"] = 155,
    ["Back"] = 36,
    ["Language settings"] = 130,
    ["Inventory"] = 73,
    [sampleEntries[1].Values.de] = 425,
}
services.TextService = {GetTextSize = function(_, text, size, font)
    assert(size == 18 and font == roblox.Enum.Font.SourceSans)
    return roblox.Vector2.new(assert(widths[text], text), 21)
end}

local fit = run(script.Fit.Source, {})
run(script.Source, {
    game = game,
    script = script,
    require = function(module) assert(module == script.Fit)
        return fit
    end,
    plugin = plugin,
    DockWidgetPluginGuiInfo = {new = function() return {} end},
    Instance = {new = newWidgetObject},
    Enum = roblox.Enum,
    UDim2 = roblox.UDim2,
    Vector2 = roblox.Vector2,
    Color3 = roblox.Color3,
})
button.Click:Fire()
assert(widget.Enabled and widget.Title == "MenuFit")
local scan, status, results = table.unpack(widget:GetChildren())
assert(scan.Text == "Scan StarterGui")
assert(status.TextWrapped and status.AutomaticSize == roblox.Enum.AutomaticSize.Y)
local initialTop = results.Position.Y.Offset
assert(initialTop >= status.Position.Y.Offset + status.AbsoluteSize.Y)
status.AbsoluteSize = roblox.Vector2.new(160, 96)
status:GetPropertyChangedSignal("AbsoluteSize"):Fire()
local narrowTop = results.Position.Y.Offset
assert(narrowTop > initialTop and narrowTop >= status.Position.Y.Offset + status.AbsoluteSize.Y)
assert(results.Size.Y.Scale == 1 and results.Size.Y.Offset == -narrowTop)

local function report(checked, flagged, skipped, tableName, matched)
    local text = status.Text
    local expected = string.format("%d checked · %d flagged · %d skipped\n%s · %d translated variants tested",
        checked, flagged, skipped, tableName, matched)
    assert(text:sub(1, #expected) == expected, "Expected " .. expected .. ", got " .. text)
    assert(not text:find("measurement error", 1, true), text)
end

local function finding(node, message)
    local label = node:GetFullName() .. "\n" .. message
    for _, row in ipairs(results:GetChildren()) do
        if row:IsA("TextButton") and row.Text == label then return row end
    end
end

selected = {}
scan.Activated:Fire()
report(4, 2, 2, "no table", 0)
assert(status.Text:find("advanced text 1, hidden 1", 1, true))
for _, preset in ipairs({"Phone", "Tablet", "Desktop"}) do
    assert(finding(buy, "source / " .. preset .. " overflow"))
end
assert(finding(starterGui.Settings.Language, "source / Phone overflow"))
for _, row in ipairs(results:GetChildren()) do
    assert(not row:IsA("TextButton") or not row.Text:find(inventoryTitle:GetFullName(), 1, true))
end

local emptyTable = roblox.Instance.new("LocalizationTable")
emptyTable.Name = "EmptyTable"
selected = {emptyTable}
scan.Activated:Fire()
report(4, 2, 2, "EmptyTable", 0)

selected = {sample}
scan.Activated:Fire()
report(4, 3, 2, "MenuFitSample", 1)
for _, preset in ipairs({"Phone", "Tablet", "Desktop"}) do
    assert(finding(inventoryTitle, "de / " .. preset .. " overflow"))
    assert(not finding(inventoryTitle, "source / " .. preset .. " overflow"))
end
finding(inventoryTitle, "de / Phone overflow").Activated:Fire()
assert(#selected == 1 and selected[1].Instance == inventoryTitle)

buy.Size = roblox.UDim2.fromOffset(350, 40)
selected = {sample}
scan.Activated:Fire()
report(4, 2, 2, "MenuFitSample", 1)
for _, row in ipairs(results:GetChildren()) do
    assert(not row:IsA("TextButton") or not row.Text:find(buy:GetFullName(), 1, true))
end
assert(finding(inventoryTitle, "de / Phone overflow"))
print("Demo scan, translation and empty table, selection callback, and widened button passed with synthetic bounds.")

-- A rounded inventory card whose content width grows with the preset.
local function add(class, name, parent)
    local instance = roblox.Instance.new(class)
    instance.Name = name
    instance.Parent = parent
    return instance
end
local equipment = add("ScreenGui", "Equipment", starterGui)
local card = add("Frame", "Card", equipment)
card.Size = roblox.UDim2.new(0.6, 0, 0, 100)
add("UICorner", "Corner", card)
local function addLabel(name, text, parent)
    local label = add("TextLabel", name, parent)
    label.Text = text
    label.TextSize = 18
    label.FontFace = inventoryTitle.FontFace
    label.Size = roblox.UDim2.new(1, 0, 0, 40)
    return label
end
local roundedTitle = addLabel("Title", "Inventory", card)
add("UICorner", "Corner", roundedTitle)
local constrained = addLabel("Constrained", "Inventory", card)
add("UICorner", "Corner", constrained)
add("UISizeConstraint", "Constraint", constrained).MaxSize = roblox.Vector2.new(200, 40)
local close = addLabel("Close", "Back", equipment)
add("UICorner", "Corner", close)

scan.Activated:Fire()
print("Rounded menu scan: " .. status.Text:gsub("\n", " | "))
report(6, 3, 3, "MenuFitSample", 2)
assert(status.Text:find("UI modifier 1", 1, true))
assert(finding(roundedTitle, "de / Phone overflow"))
for _, row in ipairs(results:GetChildren()) do
    if row:IsA("TextButton") and row.Text:find(roundedTitle:GetFullName() .. "\n", 1, true) == 1 then
        assert(row.Text == roundedTitle:GetFullName() .. "\nde / Phone overflow")
    end
end
print("Rounded card and label were measured; the constrained label was skipped.")

local function addPadding(parent, scale, offset)
    local padding = add("UIPadding", "Padding", parent)
    padding.PaddingLeft = roblox.UDim.new(scale, offset)
    padding.PaddingRight = roblox.UDim.new(scale, offset)
    return padding
end

local plain = addLabel("Plain", "Inventory", equipment)
plain.Size = roblox.UDim2.fromOffset(450, 40)
local padded = addLabel("Padded", "Inventory", equipment)
padded.Size = plain.Size
addPadding(padded, 0.04, 20)
local paddedFrame = add("Frame", "PaddedFrame", equipment)
paddedFrame.Size = roblox.UDim2.new(1, 200, 0, 100)
addPadding(paddedFrame, 0.05, 10)
local nested = addLabel("Nested", "Inventory", paddedFrame)
nested.Size = roblox.UDim2.new(0.8, 0, 0, 40)
local duplicate = addLabel("DuplicatePadding", "Inventory", equipment)
duplicate.Size = plain.Size
addPadding(duplicate, 0, 15)
addPadding(duplicate, 0, 25)

scan.Activated:Fire()
report(9, 5, 4, "MenuFitSample", 5)
assert(status.Text:find("UI modifier 2", 1, true))
for _, preset in ipairs({"Phone", "Tablet", "Desktop"}) do
    local overflow = "de / " .. preset .. " overflow"
    assert(finding(padded, overflow))
    assert(not finding(plain, overflow))
    assert(not finding(duplicate, overflow))
    assert((finding(nested, overflow) ~= nil) == (preset == "Phone"))
end
print("The padded title overflowed, its plain control fit, and parent padding affected Phone only.")

-- ScreenGui padding shrinks the assumed content rectangle before scale-sized children apply.
-- Tablet is the discriminating preset: German fits in 768 px and overflows after 180 px side padding.
local insetScreen = add("ScreenGui", "InsetScreen", starterGui)
addPadding(insetScreen, 0, 180)
local insetTitle = addLabel("InsetTitle", "Inventory", insetScreen)
local openScreen = add("ScreenGui", "OpenScreen", starterGui)
local wideTitle = addLabel("WideTitle", "Inventory", openScreen)

scan.Activated:Fire()
report(11, 7, 4, "MenuFitSample", 7)
assert(finding(insetTitle, "de / Tablet overflow"))
assert(not finding(wideTitle, "de / Tablet overflow"))
assert(finding(wideTitle, "de / Phone overflow"))
assert(not finding(insetTitle, "source / Tablet overflow"))
assert(not finding(wideTitle, "source / Tablet overflow"))
print("ScreenGui padding overflowed the inset title on Tablet while the unpadded sibling still fit.")
