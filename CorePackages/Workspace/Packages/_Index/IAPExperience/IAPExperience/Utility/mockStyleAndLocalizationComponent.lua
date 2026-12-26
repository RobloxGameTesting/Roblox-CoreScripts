local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent

local Roact = require(parent3.Roact)
local UIBlox = require(parent3.UIBlox)
local AppStyleProvider = UIBlox.App.Style.AppStyleProvider
local Constants = UIBlox.App.Style.Constants
local Foundation = require(parent3.Foundation)
local ColorMode = Foundation.Enums.ColorMode

local Dark = ColorMode.Dark
local Gotham = Constants.FontName.Gotham

local LocaleProvider = require(parent2.Locale.LocaleProvider)

return function(children)
	return Roact.createElement(LocaleProvider, {
		locale = "en-us",
		render = function()
			return Roact.createElement(AppStyleProvider, {
				style = {
					themeName = Dark,
					fontName = Gotham,
				},
			}, {
				Roact.createElement("Frame", { Size = UDim2.new(1, 0, 1, 0) }, children),
			})
		end,
	})
end