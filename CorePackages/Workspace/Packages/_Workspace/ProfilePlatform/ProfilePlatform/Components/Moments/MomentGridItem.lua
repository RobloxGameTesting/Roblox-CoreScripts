local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local BuilderIcons = require(parent.BuilderIcons)
local MomentsCommon = require(parent.MomentsCommon)
local MomentsStoreTypes = require(parent.DataHydration.MomentsStoreTypes)
local SignalsReact = require(parent.SignalsReact)
local ToMediaItem = require(parent.Moments.ToMediaItem)
local useSceneOutfitMediaItem = require(script.Parent.useSceneOutfitMediaItem)
local SceneOutfitPoster = require(script.Parent.SceneOutfitPoster)

local MomentEngagementCount = require(script.Parent.MomentEngagementCount)
local FFlagProfileMomentSceneOutfitPoster = require(parent.SharedFlags).FFlagProfileMomentSceneOutfitPoster
local FFlagMomentsPostFeedbackProfilePill = require(parent.SharedFlags).FFlagMomentsPostFeedbackProfilePill
local PostStatusBadge = require(parent.Moments.PostStatusBadge)

local View = Foundation.View
local ControlState = Foundation.Enums.ControlState
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance
local useTokens = Foundation.Hooks.useTokens
local useSignalState = SignalsReact.useSignalState

local Analytics = MomentsCommon.Analytics
local GetMomentsCapabilities = MomentsCommon.Stores.GetMomentsCapabilities
local fireAnalyticsEvent = Analytics.fireAnalyticsEvent
local EventNames = Analytics.EventNames
local makeProfileTileFields = require(ProfilePlatform.Analytics.makeProfileTileFields)

local MomentMediaTile = MomentsCommon.Media.MomentMediaTile
local GradientBackdrop = MomentsCommon.Components.GradientBackdrop

local ThumbUp = BuilderIcons.Icon.ThumbUp

local function MomentGridItem(props)
	local moment = props.moment
	local onHoverChanged = props.onHoverChanged
	local tokens = useTokens()
	local signalState = useSignalState(GetMomentsCapabilities(false).getIsEngagementMetricsEnabled)

	React.useEffect(function()
		if props.userId and moment.recommendationMetadata then
			local profileTileImpressionFields = makeProfileTileFields.makeProfileTileImpressionFields(
				moment,
				props.userId,
				"grid",
				props.index or 0
			)
			if profileTileImpressionFields then
				fireAnalyticsEvent(EventNames.ProfileMomentTileImpression, profileTileImpressionFields)
			end
		end
	end, {})

	local mediaItem = React.useMemo(function()
		return (ToMediaItem({ kind = "moment", moment = moment }))
	end, { moment.momentId })
	local sceneOutfitMediaItem
	if FFlagProfileMomentSceneOutfitPoster then
		sceneOutfitMediaItem = useSceneOutfitMediaItem(moment, mediaItem)
	end

	local onStateChanged = React.useCallback(function(p)
		onHoverChanged(p == ControlState.Hover)
	end, { onHoverChanged })

	local v = signalState and moment.metadata.likeCount ~= nil and moment.metadata.likeCount > 0

	return React.createElement(View, {
		Size = UDim2.fromScale(1, 1),
		onActivated = props.onActivated,
		onStateChanged = onStateChanged,
		stateLayer = { affordance = StateLayerAffordance.None },
		tag = "clip",
	}, {
		Media = React.createElement(MomentMediaTile, {
			mediaItem = if sceneOutfitMediaItem ~= nil then sceneOutfitMediaItem.mediaItem else mediaItem,
			isActive = props.isActive,
		}),
		ScenePoster = if sceneOutfitMediaItem ~= nil and sceneOutfitMediaItem.scenePoster ~= nil
			then React.createElement(SceneOutfitPoster, {
				content = sceneOutfitMediaItem.scenePoster,
				zIndex = 2,
			})
			else nil,

		BottomGradient = if v
			then React.createElement(GradientBackdrop, {
				anchorPoint = Vector2.new(0, 1),
				color3 = tokens.Color.Common.Scrim.Color3,
				position = UDim2.fromScale(0, 1),
				rotation = -90,
				size = UDim2.fromScale(1, 0.5),
				startingTransparency = 0,
				zIndex = if FFlagProfileMomentSceneOutfitPoster then 3 else 2,
			})
			else nil,

		Engagement = if v
			then React.createElement(View, {
				tag = "row align-x-right align-y-center gap-small position-bottom-right anchor-bottom-right auto-xy padding-small",
				ZIndex = if FFlagProfileMomentSceneOutfitPoster then 4 else 3,
			}, {
				Reactions = React.createElement(MomentEngagementCount, {
					layoutOrder = 1,
					icon = ThumbUp,
					count = moment.metadata.likeCount,
					onMedia = true,
				}),
			})
			else nil,

		StatusBadge = if FFlagMomentsPostFeedbackProfilePill
			then React.createElement(PostStatusBadge, {
				momentId = moment.momentId,
				ZIndex = 5,
			})
			else nil,
	})
end

return MomentGridItem