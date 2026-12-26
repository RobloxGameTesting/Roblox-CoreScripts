local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent
local UIBlox = require(parent.UIBlox)

UIBlox.init(require(parent.Dev.RobloxAppUIBloxConfig))
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local FoundationProvider = Foundation.FoundationProvider
local ColorMode = Foundation.Enums.ColorMode
local Device = Foundation.Enums.Device
local Rodux = require(parent.Rodux)
local DesignTokenProvider = require(parent.Style).DesignTokenProvider
local RoactRodux = require(parent.RoactRodux)
local AppStyleProvider = require(parent.Style).AppStyleProvider
local appStyleProvider = UIBlox.App.Style.AppStyleProvider
local ReactRoblox = require(parent.ReactRoblox)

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
								}, { Child = React.createElement(props, props2) }),
							}),
						}),
					}
				),
			}),
		})
	end
end

return {
	name = "AvatarExperienceCommon",
	roact = React,
	reactRoblox = ReactRoblox,
	mapStory = mapStory,
}