local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local Foundation = require(parent.Foundation)

local function getBadgeTextStyle(color: Color3, p)
	local emphasis = p.LightMode.Content.Emphasis
	local contentEmphasis = p.DarkMode.Content.Emphasis

	local success, result = pcall(function()
		return color:GetContrastingColor(emphasis.Color3, contentEmphasis.Color3)
	end)
	return if success and result == emphasis.Color3 then emphasis else contentEmphasis
end

return getBadgeTextStyle