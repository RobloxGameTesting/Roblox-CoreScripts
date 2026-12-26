local AmpV2Wizard = script:FindFirstAncestor("AmpV2Wizard")
local parent = AmpV2Wizard.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local UIBlox = require(parent.UIBlox)
UIBlox.init(require(parent.Dev.RobloxAppUIBloxConfig))
local AppStyleProvider = UIBlox.App.Style.AppStyleProvider

local RoactAppPolicy = require(parent.UniversalAppPolicy).RoactAppPolicy
local AppFeaturePolicies = require(parent.UniversalAppPolicy).AppFeaturePolicies

local Rodux = require(parent.Dev.Rodux)
local RoactRodux = require(parent.Dev.RoactRodux)
local LocalizationProvider = require(parent.Localization).LocalizationProvider
local Localization = require(parent.Dev.AppLocales).Localization

local FoundationProvider = Foundation.FoundationProvider

local store = Rodux.Store.new(function()
	return { ScreenSize = Vector2.new(390, 844) }
end, { ScreenSize = Vector2.new(390, 844) }, { Rodux.thunkMiddleware })

local localization = Localization.new("en-us")

local v = {
	Default = Foundation.Enums.ColorMode.Dark,
	Light = Foundation.Enums.ColorMode.Light,
	Dark = Foundation.Enums.ColorMode.Dark,
}

local byPlatform = {
	Default = "Desktop",
	Desktop = "Desktop",
	Tablet = "Tablet",
	Phone = "Phone",
	Console = "Console",
}

local function mapStory(props)
	return function(props2)
		return React.createElement(RoactAppPolicy.Provider, {
			policy = { AppFeaturePolicies },
			policyData = { hasWebViewSupportForFAE = true },
		}, {
			Store = React.createElement(RoactRodux.StoreProvider, { store = store }, {
				Localization = React.createElement(LocalizationProvider, {
					localization = localization,
				}, {
					Foundation = React.createElement(FoundationProvider, {
						colorMode = props2 and v[props2.theme] or v.Default,
						device = props2 and byPlatform[props2.platform] or "Desktop",
					}, {
						AppStyle = React.createElement(AppStyleProvider, {
							style = {
								themeName = props2 and v[props2.theme] or v.Default,
								fontName = "Gotham",
							},
						}, { Story = React.createElement(props, props2) }),
					}),
				}),
			}),
		})
	end
end

return {
	name = script.Parent.Name,
	roact = React,
	reactRoblox = ReactRoblox,
	mapStory = mapStory,
	storyRoots = { script.Parent },
}