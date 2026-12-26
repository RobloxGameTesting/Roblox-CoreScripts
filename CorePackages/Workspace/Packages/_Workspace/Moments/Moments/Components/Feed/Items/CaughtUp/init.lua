local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)

local FeedTypes = require(Moments.Components.Feed.FeedTypes)
local CaughtUpItem = require(script.CaughtUpItem)

local v = {
	kind = "caughtUp",

	getKey = function(_): string
		return "__feed_caught_up__"
	end,

	getAttribution = function(_)
		return nil
	end,

	render = function(_, _: number)
		return React.createElement(CaughtUpItem)
	end,
}

return { v }