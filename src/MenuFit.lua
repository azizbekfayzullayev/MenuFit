-- MenuFit scans StarterGui text for overflow on phone, tablet, and desktop sizes.
-- Select a local LocalizationTable before scanning to include matching translations.
local Selection = game:GetService("Selection")
local StarterGui = game:GetService("StarterGui")
local TextService = game:GetService("TextService")
local Fit = require(script.Fit)
local panel = plugin:CreateDockWidgetPluginGuiAsync("MenuFit",
    DockWidgetPluginGuiInfo.new(Enum.InitialDockState.Right, false, false, 460, 420, 280, 220))
panel.Title = "MenuFit"
local toggle = plugin:CreateToolbar("MenuFit"):CreateButton("MenuFit", "Check menu text overflow", "", "MenuFit")
toggle.ClickableWhenViewportHidden = true
toggle.Click:Connect(function() panel.Enabled = not panel.Enabled end)

local function control(kind, parent, label, height)
    local item = Instance.new(kind)
    item.Size = UDim2.new(1, -8, 0, height)
    item.Font = Enum.Font.SourceSans
    item.TextSize = 16
    item.TextWrapped = true
    item.Text = label
    item.BackgroundColor3 = Color3.fromRGB(46, 46, 46)
    item.TextColor3 = Color3.fromRGB(241, 241, 241)
    item.BorderSizePixel = 0
    item.Parent = parent
    return item
end
local scan = control("TextButton", panel, "Scan StarterGui", 34)
scan.BackgroundColor3 = Color3.fromRGB(0, 162, 255)
scan.TextColor3 = Color3.fromRGB(255, 255, 255)
scan.AutoButtonColor = true
local status = control("TextLabel", panel, "Select a local LocalizationTable to include translations, then scan StarterGui.", 24)
status.Position = UDim2.fromOffset(0, 35)
status.AutomaticSize = Enum.AutomaticSize.Y
status.BackgroundTransparency = 1
status.TextXAlignment = Enum.TextXAlignment.Left
local rows = Instance.new("ScrollingFrame")
rows.CanvasSize = UDim2.fromOffset(0, 0)
rows.AutomaticCanvasSize = Enum.AutomaticSize.Y
rows.BackgroundTransparency = 1
rows.BorderSizePixel = 0
rows.ScrollBarThickness = 6
rows.Parent = panel
local function positionRows()
    local top = status.Position.Y.Offset + status.AbsoluteSize.Y + 2
    rows.Position = UDim2.fromOffset(0, top)
    rows.Size = UDim2.new(1, 0, 1, -top)
end
status:GetPropertyChangedSignal("AbsoluteSize"):Connect(positionRows)
positionRows()
local layout = Instance.new("UIListLayout")
layout.SortOrder = Enum.SortOrder.LayoutOrder
layout.Parent = rows

local function check(node, translations)
    local chain = {}
    local current = node
    local stress = true
    while current and not current:IsA("ScreenGui") do
        if current:IsA("GuiObject") then
            if not current.Visible then return nil, "hidden" end
            if current.SizeConstraint ~= Enum.SizeConstraint.RelativeXY or
                current.AutomaticSize ~= Enum.AutomaticSize.None or current:IsA("ScrollingFrame") then
                return nil, "automatic or scrolling layout"
            end
            local padding
            for _, child in ipairs(current:GetChildren()) do
                if child:IsA("UIPadding") and not padding then
                    padding = child
                elseif child:IsA("UIComponent") and not child:IsA("UICorner") then
                    return nil, "UI modifier"
                end
            end
            stress = stress and current.AutoLocalize
            table.insert(chain, 1, {size = current.Size, padding = padding})
        elseif not current:IsA("Folder") then
            return nil, "outside screen UI"
        end
        current = current.Parent
    end
    if not current or not current.Enabled then return nil, "inactive screen" end
    local screenPadding
    for _, child in ipairs(current:GetChildren()) do
        if child:IsA("UIPadding") then
            if screenPadding then return nil, "UI modifier" end
            screenPadding = child
        end
    end
    if node.Text == "" then return nil, "empty text" end
    if node.TextScaled or node.RichText or node.TextWrapped or node.Font == Enum.Font.Unknown
        or node.LineHeight ~= 1 or node.Text:find("[\r\n]") then return nil, "advanced text" end
    local variants = {{"source", node.Text}}
    if stress and current.AutoLocalize then
        for _, variant in ipairs(translations[node.Text] or {}) do table.insert(variants, variant) end
    end
    local results = {}
    for i, variant in ipairs(variants) do
        local bounds = TextService:GetTextSize(variant[2], node.TextSize, node.Font, Vector2.new(100000, 100000))
        for _, preset in ipairs({{"Phone", 360, 640}, {"Tablet", 768, 1024}, {"Desktop", 1280, 720}}) do
            local width, height = preset[2], preset[3]
            if screenPadding then
                width = Fit.inset(width, screenPadding.PaddingLeft, screenPadding.PaddingRight)
                height = Fit.inset(height, screenPadding.PaddingTop, screenPadding.PaddingBottom)
            end
            for _, layer in ipairs(chain) do
                local size = layer.size
                width = Fit.axis(width, size.X.Scale, size.X.Offset)
                height = Fit.axis(height, size.Y.Scale, size.Y.Offset)
                local padding = layer.padding
                if padding then
                    width = Fit.inset(width, padding.PaddingLeft, padding.PaddingRight)
                    height = Fit.inset(height, padding.PaddingTop, padding.PaddingBottom)
                end
            end
            local kind = Fit.classify(width, height, bounds.X, bounds.Y, i == 1 and #variants == 1 and stress and current.AutoLocalize)
            if kind ~= "fit" then table.insert(results, variant[1] .. " / " .. preset[1] .. " " .. kind) end
        end
    end
    return results, #variants - 1
end

local function addRow(node, message, index)
    local row = control("TextButton", rows, node:GetFullName() .. "\n" .. message, 64)
    row.LayoutOrder = index
    row.Activated:Connect(function()
        if node:IsDescendantOf(StarterGui) then Selection:Set({node}) end
    end)
end

scan.Activated:Connect(function()
    for _, row in ipairs(rows:GetChildren()) do
        if row:IsA("TextButton") then row:Destroy() end
    end
    local checked, flagged, skipped = 0, 0, 0
    local selection = Selection:Get()
    local translations, matched = {}, 0
    local tableName = "no table"
    if #selection == 1 and selection[1]:IsA("LocalizationTable") then
        local ok, entries = pcall(function() return selection[1]:GetEntries() end)
        if not ok then status.Text = "Cannot read selected table"; return end
        translations = Fit.translations(entries or {})
        tableName = selection[1].Name
    end
    local reasons = {}
    local rowCount = 0
    for _, node in ipairs(StarterGui:GetDescendants()) do
        if node:IsA("TextLabel") or node:IsA("TextButton") then
            local ok, results, reason = pcall(check, node, translations)
            if ok and results then
                matched = matched + reason
                checked = checked + 1
                if #results > 0 then
                    flagged = flagged + 1
                    for _, message in ipairs(results) do
                        rowCount = rowCount + 1
                        addRow(node, message, rowCount)
                    end
                end
            else
                skipped = skipped + 1
                local key = ok and reason or "measurement error"
                reasons[key] = (reasons[key] or 0) + 1
            end
        end
    end
    local detail = {}
    for reason, count in pairs(reasons) do table.insert(detail, reason .. " " .. count) end
    table.sort(detail)
    status.Text = string.format("%d checked · %d flagged · %d skipped", checked, flagged, skipped) .. "\n" .. tableName .. " · " .. matched .. " translated variants tested"
    if #detail > 0 then status.Text = status.Text .. "\n" .. table.concat(detail, ", ") end
end)
