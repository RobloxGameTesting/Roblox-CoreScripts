local parent = script.Parent.Parent
local parent2 = parent.Parent

local React = require(parent2.React)

local Rodux = require(parent2.Rodux)
local RoactRodux = require(parent2.RoactRodux)
local RoactServices = require(parent2.RoactServices).RoactServices
local LocalizationProvider = require(parent2.Localization).LocalizationProvider
local Localization = require(parent2.RobloxAppLocales).Localization

local Foundation = require(parent2.Foundation)
local FoundationProvider = Foundation.FoundationProvider
local ColorMode = Foundation.Enums.ColorMode

local AppStyleProvider = require(parent2.Style).AppStyleProvider
local Constants = require(parent2.Style).Constants

local style = {
	themeName = ColorMode.Dark,
	fontName = Constants.FontName.Gotham,

	Tokens = {
		Global = {
			Size_350 = 28,
			Size_500 = 40,
		},
	},
}

local options = {
	ScreenSize = Vector2.new(500, 500),
	SetAlias = {
		Aliases = {
			byUserId = { ["1"] = "foo" },
		},
	},
}

local function fn(options, p)
	local v = p or function(p)
		return p
	end
	return Rodux.Store.new(v, options or {}, { Rodux.thunkMiddleware })
end

local localization = Localization.new("en-us")

local function mockServices(children)
	local children2 = {
		storeProvider = React.createElement(RoactRodux.StoreProvider, { store = fn(options) }, {
			foundationProvider = React.createElement(FoundationProvider, {
				colorMode = ColorMode.Dark,
			}, {
				styleProvider = React.createElement(AppStyleProvider, { style = style }, {
					localizationProvider = React.createElement(
						LocalizationProvider,
						{ localization = localization },
						children
					),
				}),
			}),
		}),
	}
	children2 = React.createElement(RoactServices.ServiceProvider, {}, children2)
	return children2
end

return { mockServices = mockServices }