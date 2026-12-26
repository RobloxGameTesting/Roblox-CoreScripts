local SocialUpsell = script:FindFirstAncestor("SocialUpsell")

local parent = SocialUpsell.Parent
local React = require(parent.React)
local ReactRoblox = require(parent.ReactRoblox)
local Foundation = require(parent.Foundation)

local FoundationProvider = Foundation.FoundationProvider

return {
	name = SocialUpsell.Name,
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
	storyRoots = { SocialUpsell },
}