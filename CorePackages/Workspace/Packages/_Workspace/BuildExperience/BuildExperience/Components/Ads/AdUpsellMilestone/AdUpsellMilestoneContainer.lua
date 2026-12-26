local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local AdUpsellMilestoneView = require(script.Parent.AdUpsellMilestoneView)
local useAdUpsellMilestoneViewModel = require(script.Parent.useAdUpsellMilestoneViewModel)

local function AdUpsellMilestoneContainer(p)
	local adUpsellMilestoneViewModel = useAdUpsellMilestoneViewModel(p)
	return React.createElement(AdUpsellMilestoneView, adUpsellMilestoneViewModel)
end

return AdUpsellMilestoneContainer