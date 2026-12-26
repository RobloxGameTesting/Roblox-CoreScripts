local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local DataHydrationTypes = require(DataHydration.DataHydrationTypes)
local Signals = require(parent.Signals)
local t = require(parent.t)

local followingResponseValidator = t.interface({
	UniverseId = t.number,
	UserId = t.number,
	CanFollow = t.boolean,
	IsFollowing = t.boolean,
	FollowingCountByType = t.optional(t.number),
	FollowingLimitByType = t.optional(t.number),
})

return { followingResponseValidator = followingResponseValidator }