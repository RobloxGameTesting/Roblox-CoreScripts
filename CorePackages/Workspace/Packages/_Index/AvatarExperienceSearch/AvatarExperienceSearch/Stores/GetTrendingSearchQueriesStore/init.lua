local AvatarExperienceSearch = script:FindFirstAncestor("AvatarExperienceSearch")
local parent = AvatarExperienceSearch.Parent

local Signals = require(parent.Signals)

local createTrendingSearchQueriesStore = require(script.createTrendingSearchQueriesStore)

return Signals.createComputed(createTrendingSearchQueriesStore)