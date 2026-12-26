local AnalyticsMetricChart = script:FindFirstAncestor("AnalyticsMetricChart")
local parent = AnalyticsMetricChart.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)
local ReactRoblox = require(parent.Dev.ReactRoblox)

local FoundationProvider = Foundation.FoundationProvider
local ColorMode = Foundation.Enums.ColorMode
local Device = Foundation.Enums.Device

local colorModes = {
	Light = ColorMode.Light,
	Dark = ColorMode.Dark,
}

local function mapStory(props)
	return function(props2)
		return React.createElement(FoundationProvider, {
			colorMode = colorModes[props2.theme],
			device = Device[props2.platform],
			preferences = props2.settings,
			scale = props2.settings and props2.settings.scale,
		}, {
			Child = React.createElement(props, props2),
		})
	end
end

return {
	name = "AnalyticsMetricChart",
	roact = React,
	reactRoblox = ReactRoblox,
	mapStory = mapStory,
	storyRoots = { AnalyticsMetricChart },
}