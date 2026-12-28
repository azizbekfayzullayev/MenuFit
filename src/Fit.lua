-- Geometry and translation helpers for the MenuFit Studio plugin.
-- All dimensions are logical pixels. Insets are excluded from the input viewport.
local Fit = {}

function Fit.axis(parent, scale, offset)
    return math.max(0, parent * scale + offset)
end

function Fit.inset(size, leading, trailing)
    local leadingPixels = size * leading.Scale + leading.Offset
    local trailingPixels = size * trailing.Scale + trailing.Offset
    return math.max(0, size - leadingPixels - trailingPixels)
end

function Fit.classify(width, height, textWidth, textHeight, stress)
    if width <= 0 or height <= 0 then return "unmeasurable" end
    if textWidth > width + 1 or textHeight > height + 1 then return "overflow" end
    if stress and textWidth * 1.3 > width + 1 then return "width risk" end
    return "fit"
end

-- Compare candidate literals from one explicitly selected local table.
-- Keep only context-free entries whose source is unique in that table.
function Fit.translations(entries)
    local seen, result = {}, {}
    for _, entry in ipairs(entries or {}) do
        if type(entry) == "table" then
            local source = entry.Source
            if type(source) == "string" and source ~= "" then
                if seen[source] then
                    result[source] = nil
                elseif (entry.Context or "") == "" then
                    local variants = {}
                    for locale, value in pairs(entry.Values or {}) do
                        if type(locale) == "string" and type(value) == "string" and value ~= ""
                            and not value:find("[{}\r\n]") then
                            table.insert(variants, {locale, value})
                        end
                    end
                    table.sort(variants, function(a, b) return a[1] < b[1] end)
                    result[source] = variants
                end
                seen[source] = true
            end
        end
    end
    return result
end

return Fit
