local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)

local FeedTypes = require(Moments.Components.Feed.FeedTypes)
local MomentUnavailableItem = require(script.MomentUnavailableItem)

local v = {
	kind = "unavailableMoment",

	getKey = function(p)
		return "__unavailable_moment__:" .. p.targetId
	end,

	getAttribution = function(_)
		return nil
	end,

	render = function(p, _: number)
		return React.createElement(MomentUnavailableItem, { isModerated = p.isModerated })
	end,
}

return { v }