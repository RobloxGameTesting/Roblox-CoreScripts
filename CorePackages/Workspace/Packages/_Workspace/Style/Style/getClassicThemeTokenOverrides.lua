local Style = script:FindFirstAncestor("Style")
local parent = Style.Parent

local Foundation = require(parent.Foundation)
local ColorMode = Foundation.Enums.ColorMode
local ThemeName = Foundation.Enums.ThemeName

local colors = {
	["Color.ActionEmphasis.Background.Color3"] = Color3.fromHex("#137F1F"),
	["Color.ActionSoftEmphasis.Background.Color3"] = Color3.fromHex("#137F1F"),
	["Color.ActionSoftEmphasis.Foreground.Color3"] = Color3.fromHex("#E2F8E3"),
}

local colors2 = {
	["Color.ActionEmphasis.Background.Color3"] = Color3.fromHex("#12891D"),
	["Color.ActionEmphasis.Foreground.Color3"] = Color3.fromHex("#FFFFFF"),
	["Color.ActionSoftEmphasis.Background.Color3"] = Color3.fromHex("#12891D"),
	["Color.ActionSoftEmphasis.Foreground.Color3"] = Color3.fromHex("#022708"),
}

local function getClassicThemeTokenOverrides(p, p2)
	if p ~= ThemeName.Classic then
		return nil
	end
	return if p2 == ColorMode.Light then colors2 else colors
end

return getClassicThemeTokenOverrides