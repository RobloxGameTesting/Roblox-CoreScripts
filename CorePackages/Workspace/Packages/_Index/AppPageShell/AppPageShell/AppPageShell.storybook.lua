local AppPageShell = script:FindFirstAncestor("AppPageShell")

local parent = AppPageShell.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local ReactRoblox = require(parent.Dev.ReactRoblox)

local FoundationProvider = Foundation.FoundationProvider

return {
	name = AppPageShell.Name,
	roact = React,
	reactRoblox = ReactRoblox,
	mapStory = function(props)
		return function(props2)
			return React.createElement(FoundationProvider, {
				theme = props2.theme,
				device = props2.platform,
			}, React.createElement(props, props2))
		end
	end,
	storyRoots = { AppPageShell },
}