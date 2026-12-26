local RobloxSubscriptionPurchaseApp = script:FindFirstAncestor("RobloxSubscriptionPurchaseApp")
local parent = RobloxSubscriptionPurchaseApp.Parent
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local UIBlox = require(parent.UIBlox)
local DesignTokenProvider = require(parent.Style).DesignTokenProvider
local LocalizationProvider = require(parent.Localization).LocalizationProvider
local Localization = require(parent.AppLocales).Localization
local RoactRodux = require(parent.RoactRodux)
local Rodux = require(parent.Rodux)

pcall(function()
	UIBlox.init(require(parent.Dev.RobloxAppUIBloxConfig))
end)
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
	name = "RobloxSubscriptionPurchaseApp",
	storyRoot = script.Parent.Parent,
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