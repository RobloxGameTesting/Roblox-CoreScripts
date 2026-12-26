local parent = script.Parent
local parent2 = parent.Parent
local Roact = require(parent2.Parent.Roact)

local AppStyleProvider = require(parent2.App.Style.AppStyleProvider)
local FoundationProvider = require(parent2.Parent.Foundation).FoundationProvider

local StyleTypes = require(parent2.App.Style.StyleTypes)

return function(children, settings)
	return Roact.createElement(
		FoundationProvider,
		{
			theme = "Dark",
			preferences = if settings
				then {
					reducedMotion = settings.reducedMotion,
					preferredTransparency = settings.preferredTransparency,
				}
				else nil,
		},
		Roact.createElement(AppStyleProvider, {
			style = {
				themeName = "Dark",
				fontName = "Gotham",
				settings = settings,
			},
		}, {
			Content = Roact.createElement("Frame", { Size = UDim2.new(1, 0, 1, 0) }, children),
		})
	)
end