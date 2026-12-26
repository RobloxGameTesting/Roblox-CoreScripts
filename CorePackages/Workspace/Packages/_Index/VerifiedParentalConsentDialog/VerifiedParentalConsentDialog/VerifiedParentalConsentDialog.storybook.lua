local VerifiedParentalConsentDialog = script:FindFirstAncestor("VerifiedParentalConsentDialog")
local parent = VerifiedParentalConsentDialog.Parent
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local UIBlox = require(parent.UIBlox)
local DesignTokenProvider = require(parent.Style).DesignTokenProvider
local LocalizationProvider = require(parent.Localization).LocalizationProvider
local Localization = require(parent.RobloxAppLocales).Localization
local RoactRodux = require(parent.RoactRodux)
local Rodux = require(parent.Rodux)

UIBlox.init(require(parent.Dev.RobloxAppUIBloxConfig))
local AppStyleProvider = UIBlox.App.Style.AppStyleProvider

local function createStore()
	local reducer = Rodux.createReducer({}, {})
	return Rodux.Store.new(reducer, nil, { Rodux.makeThunkMiddleware({}) })
end

local v = {
	Default = {
		themeName = "Dark",
		fontName = "Gotham",
	},
	Light = {
		themeName = "Light",
		fontName = "Gotham",
	},
	Dark = {
		themeName = "Dark",
		fontName = "Gotham",
	},
}

return {
	name = "VerifiedParentalConsentDialog",
	storyRoot = VerifiedParentalConsentDialog,
	roact = React,
	reactRoblox = ReactRoblox,
	mapStory = function(props)
		return function(props2)
			return React.createElement(LocalizationProvider, {
				localization = Localization.new("en-us"),
			}, {
				AppStyleProvider = React.createElement(AppStyleProvider, {
					style = props2 and v[props2.theme] or v.Default,
				}, {
					StoreProvider = React.createElement(RoactRodux.StoreProvider, { store = createStore() }, {
						DesignTokenProvider = React.createElement(DesignTokenProvider, { tokenMappers = {} }, {
							Child = React.createElement(props, props2),
						}),
					}),
				}),
			})
		end
	end,
}