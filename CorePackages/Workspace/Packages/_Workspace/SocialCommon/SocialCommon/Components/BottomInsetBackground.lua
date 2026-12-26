local SocialCommon = script:FindFirstAncestor("SocialCommon")
local parent = SocialCommon.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local RoactUtils = require(parent.RoactUtils)
local useThemeBackground = require(parent.ThemeBackground).useThemeBackground

local useStyle = UIBlox.Core.Style.useStyle
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector

return function()
	local style = useStyle()
	local hasThemeBackground = useThemeBackground() ~= nil
	local yOffset = useSelector(function(p)
		return if p.GlobalGuiInset then p.GlobalGuiInset.bottom else 0
	end)

	return React.createElement("Frame", {
		BackgroundColor3 = style.Theme.BackgroundDefault.Color,
		BackgroundTransparency = if hasThemeBackground then 1 else style.Theme.BackgroundDefault.Transparency,
		BorderSizePixel = 0,
		Position = UDim2.new(0, 0, 1, 0),
		Size = UDim2.new(1, 0, 0, yOffset),
		ZIndex = 3,
	})
end