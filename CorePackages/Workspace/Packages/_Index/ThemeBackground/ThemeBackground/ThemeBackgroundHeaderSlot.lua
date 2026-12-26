local parent = script.Parent
local parent2 = parent.Parent

local React = require(parent2.React)

local ThemeBackgroundSlice = require(parent.ThemeBackgroundSlice)
local useThemeBackground = require(parent.useThemeBackground)

local function ThemeBackgroundHeaderSlot()
	local themeBackground = useThemeBackground()
	if not themeBackground then
		return nil
	end
	return React.createElement(ThemeBackgroundSlice, {
		image = themeBackground.image,
		baseColor = themeBackground.baseColor,
	})
end

return ThemeBackgroundHeaderSlot