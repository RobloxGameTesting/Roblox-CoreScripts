local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local React = require(parent.React)
local MomentsCommon = require(parent.MomentsCommon)

local AvatarMomentContainer = require(script.Parent.AvatarMomentContainer)
local FeedTypes = require(Moments.Components.Feed.FeedTypes)
local useDeferredAvatarMomentViewModel = require(script.Parent.useDeferredAvatarMomentViewModel)
local FFlagMomentsDeferAvatarPostsHydration = require(parent.SharedFlags).FFlagMomentsDeferAvatarPostsHydration

local function DeferredAvatarMomentContainer(props)
	local deferredAvatarMomentViewModel
	if FFlagMomentsDeferAvatarPostsHydration then
		deferredAvatarMomentViewModel = useDeferredAvatarMomentViewModel(props.item)
	end

	if
		deferredAvatarMomentViewModel == nil
		or FFlagMomentsDeferAvatarPostsHydration and deferredAvatarMomentViewModel.item == nil
	then
		return React.createElement(MomentsCommon.Media.MomentMediaView, {
			momentId = props.item.moment.momentId,
			showLoadingSkeleton = true,
			suppressTapToToggle = true,
		})
	end
	return React.createElement(AvatarMomentContainer, {
		index = props.index,
		item = deferredAvatarMomentViewModel.item,
	})
end

return DeferredAvatarMomentContainer