local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local StatsCardView = require(script.Parent.StatsCardView)
local useStatsCardViewModel = require(script.Parent.useStatsCardViewModel)

local function StatsCard(p)
	local statsCardViewModel = useStatsCardViewModel(p)
	return React.createElement(StatsCardView, statsCardViewModel)
end

return StatsCard