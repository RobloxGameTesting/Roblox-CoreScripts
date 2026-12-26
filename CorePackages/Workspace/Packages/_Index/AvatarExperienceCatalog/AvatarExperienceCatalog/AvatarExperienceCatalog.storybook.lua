local AvatarExperienceCatalog = script:FindFirstAncestor("AvatarExperienceCatalog")

local parent = AvatarExperienceCatalog.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local FoundationProvider = Foundation.FoundationProvider
local ColorMode = Foundation.Enums.ColorMode
local Device = Foundation.Enums.Device
local Rodux = require(parent.Rodux)
local RoactRodux = require(parent.RoactRodux)
local LocalizationProvider = require(parent.Localization).LocalizationProvider
local appStyleProvider = require(parent.UIBlox).App.Style.AppStyleProvider

local DesignTokenProvider = require(parent.Dev.Style).DesignTokenProvider
local ReactRoblox = require(parent.Dev.ReactRoblox)
local Localization = require(parent.Dev.AppLocales).Localization
local AppStyleProvider = require(parent.Dev.Style).AppStyleProvider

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
				{ localization = Localization.new("en-us") },
				{
					AppStyleProvider = React.createElement(appStyleProvider, {
						style = props2 and v[props2.theme] or v.Default,
					}, {
						StyleProvider = React.createElement(
							AppStyleProvider,
							{ style = props2 and v[props2.theme] or v.Default },
							{
								StoreProvider = React.createElement(
									RoactRodux.StoreProvider,
									{ store = createStore() },
									{
										DesignTokenProvider = React.createElement(
											DesignTokenProvider,
											{ tokenMappers = {} },
											{
												FoundationProvider = React.createElement(FoundationProvider, {
													colorMode = colorMode,
													device = devices[props2.platform],
													preferences = props2.settings,
												}, { Child = React.createElement(props, props2) }),
											}
										),
									}
								),
							}
						),
					}),
				}
			),
		})
	end
end

return {
	name = "AvatarExperienceCatalog",
	roact = React,
	reactRoblox = ReactRoblox,
	mapStory = mapStory,
}