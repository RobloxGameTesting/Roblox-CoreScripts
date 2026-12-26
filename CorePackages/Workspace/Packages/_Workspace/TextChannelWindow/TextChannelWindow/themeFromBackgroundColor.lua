local parent = script.Parent.Parent

local Foundation = require(parent.Foundation)

local function themeFromBackgroundColor(color: Color3)
	local sum = 0.299 * color.R + 0.587 * color.G + 0.114 * color.B
	return if sum >= 0.5 then Foundation.Enums.ColorMode.Light else Foundation.Enums.ColorMode.Dark
end

return themeFromBackgroundColor