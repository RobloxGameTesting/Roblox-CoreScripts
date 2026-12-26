local LocalizationService = game:GetService("LocalizationService")

local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local React = require(parent.React)
local Style = require(parent.Style)
local Foundation = require(parent.Foundation)
local Localization = require(parent.AppLocales).Localization
local LocalizationProvider = require(parent.Localization).LocalizationProvider

local function ContextProviders(props)
	return React.createElement(Foundation.FoundationProvider, {
		colorMode = props.theme,
		overlayGui = props.overlayGui,
	}, {
		AppStyleProvider = React.createElement(Style.AppStyleProvider, {
			style = {
				themeName = props.theme,
				fontName = "Gotham",
			},
		}, {
			LocalizationProvider = React.createElement(
				LocalizationProvider,
				{
					localization = Localization.new(LocalizationService.RobloxLocaleId),
				},
				props.children
			),
		}),
	})
end

return ContextProviders