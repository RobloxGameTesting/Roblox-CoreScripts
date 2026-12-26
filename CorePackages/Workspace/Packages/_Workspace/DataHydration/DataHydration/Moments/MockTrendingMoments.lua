local DataHydration = script:FindFirstAncestor("DataHydration")
local parent = DataHydration.Parent

local MomentsTypes = require(parent.MomentsTypes)
local MomentFixtures = require(script.Parent.MomentFixtures)

local MockTrendingMoments = {}
for _, momentFeedItem in MomentFixtures.buildMomentFeedItems(1, 10) do
	table.insert(MockTrendingMoments, momentFeedItem.moment)
end

return MockTrendingMoments