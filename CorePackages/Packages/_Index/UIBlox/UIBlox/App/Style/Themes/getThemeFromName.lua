local parent = script.Parent
local parent2 = parent.Parent

local Constants = require(parent2.Constants)
local validateTheme = require(parent2.Validator.validateTheme)

local themes = {
	[Constants.ThemeName.Dark:lower()] = require(parent.DarkTheme),
	[Constants.ThemeName.Light:lower()] = require(parent.LightTheme),
}

return function(text: string)
	local theme
	if text ~= nil and #text > 0 then
		theme = themes[text:lower()]
	end

	if theme == nil then
		theme = themes[Constants.DefaultThemeName:lower()]
	end
	assert(validateTheme(theme))
	return theme
end