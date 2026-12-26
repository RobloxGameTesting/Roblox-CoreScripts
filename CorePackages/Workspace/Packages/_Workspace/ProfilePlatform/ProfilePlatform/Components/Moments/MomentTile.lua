local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local MomentsStoreTypes = require(parent.DataHydration.MomentsStoreTypes)
local ToMediaItem = require(parent.Moments.ToMediaItem)
local useSceneOutfitMediaItem = require(script.Parent.useSceneOutfitMediaItem)
local SceneOutfitPoster = require(script.Parent.SceneOutfitPoster)
local FFlagProfileMomentSceneOutfitPoster = require(parent.SharedFlags).FFlagProfileMomentSceneOutfitPoster
local FFlagMomentsPostFeedbackProfilePill = require(parent.SharedFlags).FFlagMomentsPostFeedbackProfilePill
local PostStatusBadge = require(parent.Moments.PostStatusBadge)

local useExperienceName = require(ProfilePlatform.Hooks.useExperienceName)

local View = Foundation.View
local Text = Foundation.Text
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance
local useTokens = Foundation.Hooks.useTokens

local MomentMediaTile = MomentsCommon.Media.MomentMediaTile

local function MomentTile(props)
	local moment = props.moment
	local tokens = useTokens()

	local experienceName = useExperienceName(moment.metadata.universeId)

	local mediaItem = React.useMemo(function()
		local mediaItem = ToMediaItem({ kind = "moment", moment = moment })

		mediaItem.cornerRadius = tokens.Radius.Large
		return mediaItem
	end, { moment.momentId })
	local sceneOutfitMediaItem
	if FFlagProfileMomentSceneOutfitPoster then
		sceneOutfitMediaItem = useSceneOutfitMediaItem(moment, mediaItem)
	end

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		Size = props.itemSize,
		onActivated = props.onActivated,
		stateLayer = { affordance = StateLayerAffordance.None },
		tag = "col gap-xsmall",
	}, {
		MediaContainer = React.createElement("Frame", {
			LayoutOrder = 1,
			BackgroundTransparency = 1,
			Size = UDim2.new(1, 0, 1, -48 - tokens.Gap.XSmall),
			ClipsDescendants = true,
		}, {
			Corner = React.createElement("UICorner", {
				CornerRadius = UDim.new(0, tokens.Radius.Large),
			}),
			Media = React.createElement(MomentMediaTile, {
				mediaItem = if sceneOutfitMediaItem ~= nil then sceneOutfitMediaItem.mediaItem else mediaItem,
				isActive = props.isActive,
			}),
			ScenePoster = if sceneOutfitMediaItem ~= nil and sceneOutfitMediaItem.scenePoster ~= nil
				then React.createElement(SceneOutfitPoster, {
					content = sceneOutfitMediaItem.scenePoster,
					cornerRadius = tokens.Radius.Large,
					zIndex = 2,
				})
				else nil,

			StatusBadge = if FFlagMomentsPostFeedbackProfilePill
				then React.createElement(PostStatusBadge, {
					momentId = moment.momentId,
					ZIndex = 3,
				})
				else nil,
		}),

		Footer = React.createElement(View, {
			LayoutOrder = 2,
			Size = UDim2.new(1, 0, 0, 48),
			tag = "col align-x-left align-y-top gap-xxsmall",
		}, {
			Title = React.createElement(Text, {
				LayoutOrder = 1,
				tag = "size-full-0 auto-y text-align-x-left text-truncate-end",
				fontStyle = tokens.Typography.TitleMedium,
				textStyle = tokens.Color.Content.Emphasis,
				Text = moment.metadata.experienceName or experienceName or "",
			}),
		}),
	})
end

return MomentTile