local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local SuggestedContentRatingCardView = require(script.Parent.SuggestedContentRatingCardView)
local useSuggestedContentRatingCardViewModel = require(script.Parent.useSuggestedContentRatingCardViewModel)

local function SuggestedContentRatingCardContainer(props)
	local suggestedContentRatingCardViewModel = useSuggestedContentRatingCardViewModel(props.universeId)
	if suggestedContentRatingCardViewModel.displayName == nil then
		return nil
	end
	return React.createElement(SuggestedContentRatingCardView, {
		displayName = suggestedContentRatingCardViewModel.displayName,
		isAccepting = suggestedContentRatingCardViewModel.isAccepting,
		onAccept = suggestedContentRatingCardViewModel.onAccept,
		layoutOrder = props.layoutOrder,
	})
end

return SuggestedContentRatingCardContainer