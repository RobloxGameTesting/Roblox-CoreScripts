local AppComposition = script:FindFirstAncestor("AppComposition")

local parent = AppComposition.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local ReactRoblox = require(parent.Dev.ReactRoblox)

local FoundationProvider = Foundation.FoundationProvider

return {
	name = AppComposition.Name,
	roact = React,
	reactRoblox = ReactRoblox,
	mapStory = function(props)
		return function(props2)
			return React.createElement(FoundationProvider, {
				colorMode = props2.theme,
				device = props2.platform,
			}, React.createElement(props, props2))
		end
	end,
	storyRoots = { AppComposition },
}