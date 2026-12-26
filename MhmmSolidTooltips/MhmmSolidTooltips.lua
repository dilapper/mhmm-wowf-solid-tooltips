-- Forces tooltip backgrounds to be fully opaque.

local function MakeOpaque(tooltip)
    if not tooltip or tooltip:IsForbidden() then return end

    -- Classic-style backdrop tooltips
    if tooltip.SetBackdropColor then
        tooltip:SetBackdropColor(0, 0, 0, 1)
    end

    -- NineSlice-style tooltips
    local nineSlice = tooltip.NineSlice
    if nineSlice and nineSlice.SetCenterColor then
        nineSlice:SetCenterColor(0, 0, 0, 1)
    end

    -- Solid layer underneath, so nothing shows through regardless of the template
    if not tooltip.mstBackground then
        local bg = tooltip:CreateTexture(nil, "BACKGROUND", nil, -8)
        bg:SetColorTexture(0, 0, 0, 1)
        bg:SetPoint("TOPLEFT", tooltip, "TOPLEFT", 3, -3)
        bg:SetPoint("BOTTOMRIGHT", tooltip, "BOTTOMRIGHT", -3, 3)
        tooltip.mstBackground = bg
    end
end

local tooltipNames = {
    "GameTooltip",
    "ItemRefTooltip",
    "ItemRefShoppingTooltip1",
    "ItemRefShoppingTooltip2",
    "ShoppingTooltip1",
    "ShoppingTooltip2",
    "EmbeddedItemTooltip",
}

local function Hook(name)
    local tooltip = _G[name]
    if tooltip and not tooltip.mstHooked then
        tooltip.mstHooked = true
        tooltip:HookScript("OnShow", MakeOpaque)
        if tooltip.HasScript and tooltip:HasScript("OnTooltipSetItem") then
            tooltip:HookScript("OnTooltipSetItem", MakeOpaque)
        end
        if tooltip.HasScript and tooltip:HasScript("OnTooltipSetUnit") then
            tooltip:HookScript("OnTooltipSetUnit", MakeOpaque)
        end
    end
end

local frame = CreateFrame("Frame")
frame:RegisterEvent("PLAYER_LOGIN")
frame:SetScript("OnEvent", function()
    for _, name in ipairs(tooltipNames) do
        Hook(name)
    end
end)

-- The game restyles tooltips whenever they are shown; reapply afterwards.
if type(SharedTooltip_SetBackdropStyle) == "function" then
    hooksecurefunc("SharedTooltip_SetBackdropStyle", MakeOpaque)
end
