local Foundation = script:FindFirstAncestor("Foundation")
local ColorMode = require(Foundation.Enums.ColorMode)
local Device = require(Foundation.Enums.Device)
local Flags = require(Foundation.Utility.Flags)
local ThemeName = require(Foundation.Enums.ThemeName)
local Tokens = require(Foundation.Providers.Style.Tokens)
local createStyleSheetRules = require(script.Parent.createStyleSheetRules)
local getOverrideAttributes = require(script.Parent.getOverrideAttributes)
local scaleValue = require(Foundation.Utility.scaleValue)

local function updateTokenOverrides(instance, p, p2, p3, p4: number, p5, dict)
	local overrideAttributes = getOverrideAttributes(p, p2, p3, p5)

	for attributeName, overrideAttribute in overrideAttributes do
		local v = if Flags.FoundationDisableTokenScaling then overrideAttribute else scaleValue(overrideAttribute, p4)
		instance:SetAttribute(attributeName, v)
		if dict then
			dict[attributeName] = v
		end
	end
end

return updateTokenOverrides