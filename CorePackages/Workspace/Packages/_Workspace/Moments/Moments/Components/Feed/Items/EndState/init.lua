local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)

local FeedTypes = require(Moments.Components.Feed.FeedTypes)
local MomentsEndStateItem = require(script.MomentsEndStateItem)

local v = {
	kind = "endState",

	getKey = function(_): string
		return "__feed_end_state__"
	end,

	getAttribution = function(_)
		return nil
	end,

	render = function(_, _: number)
		return React.createElement(MomentsEndStateItem)
	end,
}

return { v }