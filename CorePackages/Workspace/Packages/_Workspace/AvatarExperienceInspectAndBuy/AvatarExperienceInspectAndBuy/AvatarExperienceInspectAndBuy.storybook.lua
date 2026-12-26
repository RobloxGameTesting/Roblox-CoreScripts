local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")

local parent = AvatarExperienceInspectAndBuy.Parent
local React = require(parent.React)
local ReactRoblox = require(parent.Dev.ReactRoblox)
local UIBlox = require(parent.UIBlox)
local DesignTokenProvider = require(parent.Style).DesignTokenProvider
local LocalizationProvider = require(parent.Localization).LocalizationProvider
local RoactRodux = require(parent.RoactRodux)
local Rodux = require(parent.Rodux)
local Foundation = require(parent.Foundation)
local FoundationProvider = Foundation.FoundationProvider
local ColorMode = Foundation.Enums.ColorMode
local Device = Foundation.Enums.Device

UIBlox.init(require(parent.Dev.RobloxAppUIBloxConfig))

local AppStyleProvider = UIBlox.App.Style.AppStyleProvider

local function createLocalization()
	return {
		Format = function(_, p: string): string
			return p
		end,
		GetLocale = function(): string
			return "locale"
		end,
	}
end

local function createStore()
	local reducer = Rodux.createReducer({}, {})
	return Rodux.Store.new(reducer, nil, { Rodux.makeThunkMiddleware({}) })
end

local colorModes = {
	Light = ColorMode.Light,
	Dark = ColorMode.Dark,
}

local devices = {
	Console = Device.Console,
	Desktop = Device.Desktop,
}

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
	name = "AvatarExperienceInspectAndBuy",
	storyRoot = AvatarExperienceInspectAndBuy,
	roact = React,
	reactRoblox = ReactRoblox,
	mapStory = function(props)
		return function(props2)
			local colorMode = colorModes[props2.theme]

			return React.createElement(LocalizationProvider, { localization = createLocalization() }, {
				AppStyleProvider = React.createElement(AppStyleProvider, {
					style = props2 and v[props2.theme] or v.Default,
				}, {
					StoreProvider = React.createElement(RoactRodux.StoreProvider, { store = createStore() }, {
						DesignTokenProvider = React.createElement(DesignTokenProvider, { tokenMappers = {} }, {
							FoundationProvider = React.createElement(FoundationProvider, {
								colorMode = colorMode,
								device = devices[props2.platform],
								preferences = props2.settings,
							}, { Child = React.createElement(props, props2) }),
						}),
					}),
				}),
			})
		end
	end,
}