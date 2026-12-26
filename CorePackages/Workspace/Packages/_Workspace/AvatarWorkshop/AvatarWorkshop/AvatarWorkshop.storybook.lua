local AvatarWorkshop = script:FindFirstAncestor("AvatarWorkshop")

local parent = AvatarWorkshop.Parent
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)

local ContextProviders = require(AvatarWorkshop.Internal.ContextProviders)

return {
	name = AvatarWorkshop.Name,
	roact = React,
	reactRoblox = ReactRoblox,
	storyRoots = { AvatarWorkshop },
	mapStory = function(props)
		return function(props2)
			return React.createElement(ContextProviders, {
				theme = props2.theme,
				overlayGui = props2.focus,
			}, React.createElement(props, props2))
		end
	end,
}