local Package = script.Parent.Parent.Parent
local validateFontInfo = require(Package.Core.Style.Validator.validateFontInfo)
local StyleTypes = require(Package.App.Style.StyleTypes)

local function getFontFromFontStyle(p)
	return p.FontFace or p.Font
end

return getFontFromFontStyle