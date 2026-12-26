local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent
local React = require(parent.React)

local FFlagEnablePaidAds = require(BuildExperience.Flags.FFlagEnablePaidAds)
local FFlagBuildAgentAdCampaignCard = require(BuildExperience.Flags.FFlagBuildAgentAdCampaignCard)
local CreateAdCampaignSheetView = require(script.Parent.CreateAdCampaignSheetView)
local useCreateAdCampaignSheetViewModel = require(script.Parent.useCreateAdCampaignSheetViewModel)

local function getCampaignTerms(props) -- 2 equivalent calls inferred from this helper
	if props.runStartTimeMs == nil then
		return nil
	end

	return { runStartTimeMs = props.runStartTimeMs }
end

local function MountedCreateAdCampaignSheet(p)
	local createAdCampaignSheetViewModel = useCreateAdCampaignSheetViewModel(p)
	return React.createElement(CreateAdCampaignSheetView, createAdCampaignSheetViewModel)
end

local function CreateAdCampaignSheetContainer(props)
	local state, setState = React.useState(props.isOpen)

	local isOpen = FFlagEnablePaidAds and props.isOpen
	local state2, setState2 = React.useState({
		wasOpen = isOpen,
		terms = if isOpen then getCampaignTerms(props) else nil, -- inferred equivalent call
	})
	local currentState = state2

	local flag = state2.wasOpen ~= isOpen
	local flag2 = false
	if FFlagBuildAgentAdCampaignCard and isOpen and props.runStartTimeMs ~= nil then
		local terms = state2.terms
		flag2 = terms == nil or terms.runStartTimeMs ~= props.runStartTimeMs
	end

	if flag or FFlagBuildAgentAdCampaignCard and flag2 then
		local v = {
			wasOpen = isOpen,
			terms = if isOpen then getCampaignTerms(props) else state2.terms, -- inferred equivalent call
		}
		setState2(v)
		currentState = v
	end

	React.useEffect(function()
		if props.isOpen then
			setState(true)
		end
	end, { props.isOpen })

	if not state or FFlagEnablePaidAds and props.campaignOffers == nil then
		return nil
	end

	local props2 = props
	if FFlagEnablePaidAds then
		local terms = currentState.terms
		if terms == nil then
			return nil
		end
		props2 = table.clone(props)
		props2.runStartTimeMs = terms.runStartTimeMs
	end

	return React.createElement(MountedCreateAdCampaignSheet, props2)
end

return CreateAdCampaignSheetContainer