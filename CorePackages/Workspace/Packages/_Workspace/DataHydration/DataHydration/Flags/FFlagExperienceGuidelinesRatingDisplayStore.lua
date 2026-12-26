local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local FFlagDataHydrationAccountReset = require(parent.SharedFlags).FFlagDataHydrationAccountReset

return game:DefineFastFlag("ExperienceGuidelinesRatingDisplayStore", false) and FFlagDataHydrationAccountReset