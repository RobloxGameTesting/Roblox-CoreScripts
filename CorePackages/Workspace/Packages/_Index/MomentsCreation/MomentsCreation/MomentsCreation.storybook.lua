local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactRoblox = require(parent.Dev.ReactRoblox)

local ColorMode = Foundation.Enums.ColorMode
local Device = Foundation.Enums.Device
local FoundationProvider = Foundation.FoundationProvider

local colorModes = {
	Dark = ColorMode.Dark,
	Light = ColorMode.Light,
}

local function mapStory(props)
	return function(props2)
		return React.createElement(FoundationProvider, {
			colorMode = colorModes[props2.theme] or ColorMode.Dark,
			device = Device[props2.platform] or Device.Phone,
			preferences = props2.settings,
			scale = props2.settings and props2.settings.scale,
		}, {
			Child = React.createElement(props, props2),
		})
	end
end

return {
	name = "MomentsCreation",
	roact = React,
	reactRoblox = ReactRoblox,
	mapStory = mapStory,
	storyRoots = { MomentsCreation },
}