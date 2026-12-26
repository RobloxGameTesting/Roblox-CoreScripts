local InExperienceShop = script:FindFirstAncestor("InExperienceShop")

local parent = InExperienceShop.Parent
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)

local ContextProviders = require(InExperienceShop.Internal.ContextProviders)

return {
	name = InExperienceShop.Name,
	roact = React,
	reactRoblox = ReactRoblox,
	storyRoots = { InExperienceShop.Components },
	mapStory = function(props)
		return function(props2)
			return React.createElement(ContextProviders, {
				theme = props2.theme,
				overlayGui = props2.focus,
			}, React.createElement(props, props2))
		end
	end,
}