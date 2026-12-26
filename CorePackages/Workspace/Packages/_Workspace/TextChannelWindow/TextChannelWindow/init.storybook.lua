local TextChannelWindow = script:FindFirstAncestor("TextChannelWindow")

local parent = TextChannelWindow.Parent
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local Foundation = require(parent.Foundation)

local FoundationProvider = Foundation.FoundationProvider

return {
	name = TextChannelWindow.Name,
	roact = React,
	reactRoblox = ReactRoblox,
	storyRoots = { TextChannelWindow },
	mapStory = function(props)
		return function(props2)
			return React.createElement(FoundationProvider, {
				colorMode = props2 and props2.theme,
				device = props2 and props2.platform,
			}, React.createElement(props, props2))
		end
	end,
}