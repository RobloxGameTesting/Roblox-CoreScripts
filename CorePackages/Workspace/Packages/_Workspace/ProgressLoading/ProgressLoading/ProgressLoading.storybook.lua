local ProgressLoading = script:FindFirstAncestor("ProgressLoading")
local parent = ProgressLoading.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)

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

local function mapStory(props)
	return function(props2)
		return React.createElement(FoundationProvider, {
			colorMode = props2 and v[props2.theme] or v.Default,
			device = props2 and byPlatform[props2.platform] or "Desktop",
		}, {
			Story = React.createElement(props, props2),
		})
	end
end

return {
	name = "ProgressLoading",
	storyRoot = ProgressLoading,
	roact = React,
	reactRoblox = ReactRoblox,
	mapStory = mapStory,
}