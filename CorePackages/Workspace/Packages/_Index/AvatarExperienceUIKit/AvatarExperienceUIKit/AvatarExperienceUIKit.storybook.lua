local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent
local UIBlox = require(parent.UIBlox)

UIBlox.init(require(parent.Dev.RobloxAppUIBloxConfig))
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local FoundationProvider = Foundation.FoundationProvider
local ColorMode = Foundation.Enums.ColorMode
local Device = Foundation.Enums.Device
local Rodux = require(parent.Dev.Rodux)
local DesignTokenProvider = require(parent.Style).DesignTokenProvider
local RoactRodux = require(parent.Dev.RoactRodux)
local AppStyleProvider = require(parent.Style).AppStyleProvider
local appStyleProvider = UIBlox.App.Style.AppStyleProvider
local ReactRoblox = require(parent.Dev.ReactRoblox)
local LocalizationProvider = require(parent.Localization).LocalizationProvider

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
	return Rodux.Store.new(Rodux.createReducer({}, {}))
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

local function mapStory(props)
	return function(props2)
		local colorMode = colorModes[props2.theme]
		local children

		if props2.definition.foundationOnly then
			children = {
				StoreProvider = React.createElement(RoactRodux.StoreProvider, { store = createStore() }, {
					FoundationProvider = React.createElement(FoundationProvider, {
						colorMode = colorMode,
						device = devices[props2.platform],
						preferences = props2.settings,
						scale = props2.settings and props2.settings.scale,
					}, { Child = React.createElement(props, props2) }),
				}),
			}
		else
			children = {
				AppStyleProvider = React.createElement(appStyleProvider, {
					style = props2 and v[props2.theme] or v.Default,
				}, {
					StyleProvider = React.createElement(
						AppStyleProvider,
						{ style = props2 and v[props2.theme] or v.Default },
						{
							StoreProvider = React.createElement(RoactRodux.StoreProvider, { store = createStore() }, {
								DesignTokenProvider = React.createElement(DesignTokenProvider, { tokenMappers = {} }, {
									FoundationProvider = React.createElement(FoundationProvider, {
										colorMode = colorMode,
										device = devices[props2.platform],
										preferences = props2.settings,
										scale = props2.settings and props2.settings.scale,
									}, { Child = React.createElement(props, props2) }),
								}),
							}),
						}
					),
				}),
			}
		end
		return React.createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.fromScale(1, 0),
			BackgroundTransparency = 1,
		}, {
			UIPadding = React.createElement("UIPadding", {
				PaddingTop = UDim.new(0, 10),
				PaddingBottom = UDim.new(0, 10),
				PaddingLeft = UDim.new(0, 10),
				PaddingRight = UDim.new(0, 10),
			}),
			LocalizationProvider = React.createElement(
				LocalizationProvider,
				{ localization = createLocalization() },
				children
			),
		})
	end
end

return {
	name = "UIKit",
	group = "AvatarExperience",
	roact = React,
	reactRoblox = ReactRoblox,
	mapStory = mapStory,
}