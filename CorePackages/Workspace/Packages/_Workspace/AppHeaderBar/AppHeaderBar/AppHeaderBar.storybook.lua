local AppHeaderBar = script:FindFirstAncestor("AppHeaderBar")
local parent = AppHeaderBar.Parent
local RoactCompat = require(parent.Dev.RoactCompat)
local React = require(parent.React)
local RobloxAppUIBloxConfig = require(parent.Dev.RobloxAppUIBloxConfig)
local UIBlox = require(parent.UIBlox)

UIBlox.init(RobloxAppUIBloxConfig)

local Foundation = require(parent.Foundation)
local ColorMode = Foundation.Enums.ColorMode

local AppStyleProvider = UIBlox.App.Style.AppStyleProvider
local Constants = UIBlox.App.Style.Constants
local Light = ColorMode.Light
local Dark = ColorMode.Dark
local Gotham = Constants.FontName.Gotham

RoactCompat.setGlobalConfig({ elementTracing = true })

local byTheme = {
	Default = {
		themeName = Light,
		fontName = Gotham,
	},
	Light = {
		themeName = Light,
		fontName = Gotham,
	},
	Dark = {
		themeName = Dark,
		fontName = Gotham,
	},
}

local deviceTypes = {
	Console = Constants.DeviceType.Console,
	Desktop = Constants.DeviceType.Desktop,
}

return {
	name = "AppHeaderBar",
	storyRoots = { AppHeaderBar },
	roact = RoactCompat,
	mapStory = function(props)
		return function(props2)
			local entry = byTheme[props2.theme]
			return React.createElement(AppStyleProvider, {
				style = {
					themeName = entry.themeName,
					fontName = entry.fontName,
					deviceType = deviceTypes[props2.platform],
					settings = props2.settings,
				},
			}, {
				Child = React.createElement(props, props2),
			})
		end
	end,
}