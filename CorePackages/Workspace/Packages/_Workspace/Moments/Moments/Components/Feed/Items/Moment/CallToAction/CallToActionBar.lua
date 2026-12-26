local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local React = require(parent.React)
local SignalsReact = require(parent.SignalsReact)

local Button = Foundation.Button
local Image = Foundation.Image
local Skeleton = Foundation.Skeleton
local Text = Foundation.Text
local View = Foundation.View

local IconSize = Foundation.Enums.IconSize
local Radius = Foundation.Enums.Radius
local getRbxThumb = Foundation.Utility.getRbxThumb
local useTokens = Foundation.Hooks.useTokens
local useScaledValue = Foundation.Hooks.useScaledValue
local useLocalization = Localization.Hooks.useLocalization
local useSignalState = SignalsReact.useSignalState

local useExperienceDetails = require(Moments.Hooks.useExperienceDetails)
local useIsTvRemoteDevice = require(parent.RoactUtils).Hooks.useIsTvRemoteDevice

local GetMomentsPreferencesStore = require(Moments.Stores.GetMomentsPreferencesStore)
local GetFFlagMomentsAndroidTvEnabled = require(Moments.Flags.GetFFlagMomentsAndroidTvEnabled)

local ImageWithSkeleton = require(Moments.Components.ImageWithSkeleton)
local FeedContext = require(Moments.Components.Feed.FeedContext)
local FeedTypes = require(Moments.Components.Feed.FeedTypes)
local MomentContext = require(script.Parent.Parent.MomentContext)

local getExperienceDetailsSheetStore = require(Moments.ExperienceDetailsSheet.Sheet.getExperienceDetailsSheetStore)
local JoinButton = require(Moments.ExperienceDetailsSheet.Join.JoinButton)
local PostStatusRowContainer = require(Moments.Components.PostFeedback.PostStatusRow.PostStatusRowContainer)
local usePendingMomentRecord = require(Moments.Components.PostFeedback.usePendingMomentRecord)
local FFlagMomentsServeEDPVideos = require(parent.SharedFlags).FFlagMomentsServeEDPVideos
local FFlagMomentsPostFeedbackFeedStatus = require(parent.SharedFlags).FFlagMomentsPostFeedbackFeedStatus

local defineFastFlag = game:DefineFastFlag("MomentsFixExperienceHandleVerifiedSpacing", false)

local FFlagMomentsFixRecommendationImpressionLifecycle = require(Moments.Flags.FFlagMomentsFixRecommendationImpressionLifecycle)
local FFlagMomentsJoinImpression = require(Moments.Flags.FFlagMomentsJoinImpression)
local FFlagMomentsFollowingFeed = require(Moments.Flags.FFlagMomentsFollowingFeed)
local FFlagMomentsRecommendationFeedType = require(Moments.Flags.FFlagMomentsRecommendationFeedType)
local FFlagMomentsShowIarcRating = require(Moments.Flags.FFlagMomentsShowIarcRating)

local FFlagExperienceGuidelinesRatingDisplayStore = require(parent.DataHydration.FFlagExperienceGuidelinesRatingDisplayStore)

local useGetRatingDisplayByUniverseId = if FFlagMomentsShowIarcRating and FFlagExperienceGuidelinesRatingDisplayStore
	then require(parent.SocialCommon.useGetRatingDisplayByUniverseId)
	else nil

local VerifiedBadge = if defineFastFlag then require(parent.VerifiedBadges.VerifiedBadge) else nil

local v = { join = "Feature.Moments.Action.Play" }

local result = utf8.char(57344)

local function useIarcRatingIconElement(universeId: number, isPending: boolean, flag: boolean, yOffset: number)
	local universeId2 = if universeId > 0 and not isPending then universeId else nil
	local getRatingDisplayByUniverseId = useGetRatingDisplayByUniverseId(universeId2)

	local fullIconVariant
	if type(getRatingDisplayByUniverseId) == "table" then
		fullIconVariant = getRatingDisplayByUniverseId.fullIconVariant
	end
	local contentId = if type(fullIconVariant) == "table" then fullIconVariant.contentId else nil
	local aspectRatio = if type(fullIconVariant) == "table" then fullIconVariant.aspectRatio else nil
	if
		not flag
		and type(contentId) == "string"
		and contentId ~= ""
		and type(aspectRatio) == "number"
		and aspectRatio > 0
	then
		return React.createElement(Image, {
			LayoutOrder = 2,
			Image = contentId,
			Size = UDim2.fromOffset(yOffset * aspectRatio, yOffset),
			ScaleType = Enum.ScaleType.Fit,
			tag = "no-flex",
			testId = "moments-experience-iarc-rating-icon",
		})
	end
	return nil
end

local function withIarcRatingIcon(p, iarcRatingIcon) -- 1 equivalent call inferred from this helper
	if iarcRatingIcon ~= nil then
		p.IarcRatingIcon = iarcRatingIcon
	end
	return p
end

local function CallToActionBar(props)
	local localization = useLocalization(v)
	local tokens = useTokens()
	local moment = MomentContext.useMoment()
	local store = moment.store
	local data = store.getData(false)
	local flag = data.kind == "ad"

	local advertiser = if data.kind == "ad" then data.advertiser else nil
	local placeId = if data.kind == "experience" then data.placeId else 0
	local universeId = if data.kind == "experience" then data.universeId else 0

	local isDisabled = useSignalState(GetMomentsPreferencesStore(false).getIsTeleporting)
	local isDisabled2 = useSignalState(store.getIsModerated)
	local fFlagMomentsAndroidTvEnabled = GetFFlagMomentsAndroidTvEnabled()
	local isTvRemoteDevice = useIsTvRemoteDevice()

	local experienceDetails = useExperienceDetails(if flag then nil else universeId)
	local placeId2 = if FFlagMomentsServeEDPVideos and placeId == 0 and experienceDetails.rootPlaceId ~= nil
		then experienceDetails.rootPlaceId
		else placeId

	local v2 = FFlagMomentsServeEDPVideos and not flag and universeId ~= 0 and placeId2 == 0
	local scaledValue = useScaledValue(160)
	local feedOptional

	if
		FFlagMomentsFixRecommendationImpressionLifecycle
		or FFlagMomentsFollowingFeed
		or FFlagMomentsRecommendationFeedType
	then
		feedOptional = FeedContext.useFeedOptional()
	end

	local recommendationSource = if (FFlagMomentsFollowingFeed or FFlagMomentsRecommendationFeedType) and feedOptional ~= nil
		then feedOptional.recommendationSource
		else nil

	local pendingMomentRecord
	if FFlagMomentsPostFeedbackFeedStatus then
		pendingMomentRecord = usePendingMomentRecord(data.momentId)
	end
	local isPending = pendingMomentRecord ~= nil and data.kind == "experience" and data.isPending == true

	local iarcRatingIconElement
	if FFlagMomentsShowIarcRating and FFlagExperienceGuidelinesRatingDisplayStore then
		iarcRatingIconElement = useIarcRatingIconElement(universeId, isPending, v2, tokens.Size.Size_1300)
	end

	local image
	if flag then
		image = if advertiser then advertiser.iconImage else nil
	elseif universeId ~= 0 then
		image = getRbxThumb(Foundation.Enums.ThumbnailType.GameIcon, universeId)
	else
		image = getRbxThumb(Foundation.Enums.ThumbnailType.Asset, placeId2)
	end

	if isPending then
		return React.createElement(PostStatusRowContainer, {
			momentId = data.momentId,
			LayoutOrder = props.LayoutOrder,
		})
	end

	if not flag and placeId2 == 0 and not v2 then
		return nil
	end

	local text
	if FFlagMomentsServeEDPVideos and v2 then
		text = nil
	elseif flag then
		text = if advertiser then advertiser.title else nil
	else
		text = experienceDetails.name
	end

	local v3
	if FFlagMomentsServeEDPVideos and v2 then
		v3 = nil
	elseif flag then
		v3 = if advertiser then advertiser.subtitle else nil
	else
		v3 = experienceDetails.creatorName
	end

	local verified
	if flag then
		verified = advertiser ~= nil and advertiser.isVerified
	else
		verified = experienceDetails.isCreatorVerified == true
	end
	local text2 = if flag and advertiser then advertiser.ctaText else localization.join

	local text3 = if not defineFastFlag and v3 and verified then `{v3} {result}` else v3

	local size_1000 = tokens.Size.Size_1000

	local thumbnail = React.createElement(ImageWithSkeleton, {
		LayoutOrder = 1,
		Image = image,
		Size = UDim2.fromOffset(size_1000, size_1000),
		radius = Radius.Medium,
		backgroundStyle = tokens.Color.Shift.Shift_300,
	})

	local metadata = React.createElement(
		View,
		{ LayoutOrder = 2, tag = "col align-x-left align-y-center grow gap-xsmall auto-y" },
		{
			Title = if text
				then React.createElement(Text, {
					LayoutOrder = 1,
					tag = "size-full-0 auto-y text-title-medium text-align-x-left text-align-y-top text-truncate-end content-emphasis",
					Text = text,
				})
				else React.createElement(Skeleton, {
					LayoutOrder = 1,
					Size = UDim2.fromOffset(scaledValue, tokens.Size.Size_400),
					testId = FFlagMomentsServeEDPVideos and "moments-experience-title-skeleton" or nil,
				}),

			Subtitle = if defineFastFlag and text3 then React.createElement(
					View,
					{
						LayoutOrder = 2,
						tag = "row align-x-left align-y-center gap-xsmall size-full-0 auto-y",
						testId = "moments-experience-handle",
					},
					{
						Handle = React.createElement(Text, {
							LayoutOrder = 1,
							tag = "shrink auto-xy text-body-medium text-align-x-left text-align-y-center text-truncate-end content-default",
							Text = text3,
						}),
						VerifiedBadge = if verified
							then React.createElement(VerifiedBadge, {
								LayoutOrder = 2,
								size = IconSize.XSmall,
								testId = "moments-experience-verified-badge",
							})
							else nil,
					}
				)
				elseif text3 then React.createElement(Text, {
					LayoutOrder = 2,
					tag = "auto-xy text-body-medium text-align-x-left text-align-y-center text-truncate-end content-default",
					Text = text3,
				})
				else nil,
		}
	)

	local mediaAndMetadata = React.createElement(View, {
		LayoutOrder = 1,
		tag = "row align-x-left align-y-center grow gap-medium auto-y",
		testId = "moments-experience-row",

		onActivated = if not (flag or isDisabled2 or FFlagMomentsServeEDPVideos and placeId2 == 0)
			then function()
				getExperienceDetailsSheetStore(false).open({
					placeId = placeId2,
					universeId = universeId,
					feedItemId = data.feedItemId,
					tracingId = data.feedSessionId,
					contentType = data.contentType,
					recommendationSource = recommendationSource,
					onBeforeJoin = if FFlagMomentsFixRecommendationImpressionLifecycle and feedOptional ~= nil
						then feedOptional.flushView
						else nil,
				})
			end
			else nil,

		stateLayer = if not (flag or isDisabled2 or FFlagMomentsServeEDPVideos and placeId2 == 0)
			then { affordance = Foundation.Enums.StateLayerAffordance.None }
			else nil,

		selection = if fFlagMomentsAndroidTvEnabled and isTvRemoteDevice then { Selectable = false } else nil,
	}, {
		Thumbnail = thumbnail,
		Metadata = metadata,
	})

	local layoutOrder = if FFlagMomentsShowIarcRating then 3 else 2
	local v4 = {
		MediaAndMetadata = mediaAndMetadata,
		CtaButton = if fFlagMomentsAndroidTvEnabled and isTvRemoteDevice then nil
			elseif flag then React.createElement(Button, {
				LayoutOrder = layoutOrder,
				isDisabled = isDisabled or isDisabled2,
				onActivated = function() end,
				size = Foundation.Enums.InputSize.Medium,
				text = text2,
				variant = Foundation.Enums.ButtonVariant.Emphasis,
			})
			elseif not FFlagMomentsServeEDPVideos or placeId2 ~= 0 then React.createElement(JoinButton, {
				LayoutOrder = layoutOrder,
				context = {
					placeId = placeId2,
					universeId = universeId,
					feedItemId = data.feedItemId,
					tracingId = data.feedSessionId,
					contentType = data.contentType,
					recommendationSource = recommendationSource,
				},
				text = text2,
				isDisabled = isDisabled2 or not FFlagMomentsServeEDPVideos and placeId2 == 0,

				reportsImpression = FFlagMomentsJoinImpression,
			})
			else nil,
	}

	return React.createElement(View, {
		LayoutOrder = props.LayoutOrder,
		tag = "row align-x-left align-y-center gap-medium size-full-0 auto-y",
	}, if FFlagMomentsShowIarcRating then withIarcRatingIcon(v4, iarcRatingIconElement) else v4) -- inferred equivalent call
end

return React.memo(CallToActionBar)