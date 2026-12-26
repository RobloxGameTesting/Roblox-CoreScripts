local SettingReactView = script:FindFirstAncestor("SettingReactView")
local parent = SettingReactView.Parent
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local Foundation = require(parent.Foundation)
local FoundationProvider = Foundation.FoundationProvider

local v = {
	Default = Foundation.Enums.ColorMode.Dark,
	Light = Foundation.Enums.ColorMode.Light,
	Dark = Foundation.Enums.ColorMode.Dark,
}

local byPlatform = {
	Default = "Desktop",
	Desktop = "Desktop",
	Console = "Console",
}

local function StoryBookMapStory(props)
	return function(props2)
		return React.createElement(FoundationProvider, {
			colorMode = props2 and v[props2.theme] or v.Default,
			device = props2 and byPlatform[props2.platform] or "Desktop",
		}, React.createElement(props, props2))
	end
end

return {
	name = SettingReactView.Name,
	storyRoot = SettingReactView,
	roact = React,
	reactRoblox = ReactRoblox,
	mapStory = StoryBookMapStory,
}