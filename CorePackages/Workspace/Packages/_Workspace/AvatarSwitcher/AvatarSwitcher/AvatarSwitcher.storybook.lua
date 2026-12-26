local AvatarSwitcher = script:FindFirstAncestor("AvatarSwitcher")

local parent = AvatarSwitcher.Parent
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)

local ContextProviders = require(AvatarSwitcher.Internal.ContextProviders)

return {
	name = AvatarSwitcher.Name,
	roact = React,
	reactRoblox = ReactRoblox,
	storyRoots = { AvatarSwitcher.Components },
	mapStory = function(props)
		return function(props2)
			return React.createElement(ContextProviders, {
				theme = props2.theme,
				overlayGui = props2.focus,
			}, React.createElement(props, props2))
		end
	end,
}