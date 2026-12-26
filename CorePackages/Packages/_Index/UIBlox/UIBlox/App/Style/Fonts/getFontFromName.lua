local parent = script.Parent
local parent2 = parent.Parent

local Constants = require(parent2.Constants)
local validateFont = require(parent2.Validator.validateFont)
local FontLoader = require(script.Parent.FontLoader)
local StyleTypes = require(parent2.StyleTypes)

return function(text, p)
	local fontLoader = FontLoader.new(p)
	local fonts = {
		[Constants.FontName.Gotham:lower()] = fontLoader:loadFont(),
		[Constants.FontName.Classic:lower()] = fontLoader:loadFont(Enum.Font.Cartoon),
	}
	local font
	if text ~= nil and #text > 0 then
		font = fonts[text:lower()]
	end

	if font == nil then
		font = fonts[Constants.DefaultFontName:lower()]
	end

	assert(validateFont(font))
	return font
end