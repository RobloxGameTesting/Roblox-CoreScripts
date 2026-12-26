local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local UIBlox = require(parent.UIBlox)
local HorizontalPageMargin = UIBlox.App.Container.HorizontalPageMargin
local View = Foundation.View
local Text = Foundation.Text
local Image = Foundation.Image
local Skeleton = Foundation.Skeleton
local getRbxThumb = Foundation.Utility.getRbxThumb
local useTokens = Foundation.Hooks.useTokens
local Radius = Foundation.Enums.Radius
local ThumbnailSize = Foundation.Enums.ThumbnailSize
local ThumbnailType = Foundation.Enums.ThumbnailType
local StateLayerAffordance = Foundation.Enums.StateLayerAffordance

local useProfileJsonComponent = require(ProfilePlatform.Hooks.useProfileJsonComponent)
local Enums = require(ProfilePlatform.Common.Enums)
local TextKeys = require(ProfilePlatform.Common.TextKeys)
local getDeepValue = require(ProfilePlatform.Utils.getDeepValue)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useProfileWrapperContext = require(ProfilePlatform.Contexts.useProfileWrapperContext)
local NetworkingGames = require(ProfilePlatform.Networking.NetworkingGames)

local RoactUtils = require(parent.RoactUtils)
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useNavigation = require(parent.Navigation).useNavigation
local OpenGameDetails = require(parent.GameDetail).OpenGameDetails
local RoactAnalyticsCommonGameEvents = require(parent.RoactServiceTags).RoactAnalyticsCommonGameEvents
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local AppPage = require(parent.RobloxAppEnums).AppPage
local ContentProvider = game:GetService("ContentProvider")

local FFlagProfileCurrentlyPlayingEDPFromNameAndThumbnail = require(ProfilePlatform.Flags.FFlagProfileCurrentlyPlayingEDPFromNameAndThumbnail)
local FFlagProfileCurrentlyPlayingEDPFromCard = require(ProfilePlatform.Flags.FFlagProfileCurrentlyPlayingEDPFromCard)

local FFlagProfilePlatformImproveGameDetailsAnalytics = require(parent.SharedFlags).FFlagProfilePlatformImproveGameDetailsAnalytics
local FFlagJoinabilityCTAContextCopy = require(parent.SharedFlags).FFlagJoinabilityCTAContextCopy
local FFlagSocialPlayIarcRatingLogo = require(parent.SharedFlags).FFlagSocialPlayIarcRatingLogo

local FFlagExperienceGuidelinesRatingDisplayStore = require(parent.DataHydration.FFlagExperienceGuidelinesRatingDisplayStore)

local useGetFullRatingIcon = if FFlagSocialPlayIarcRatingLogo and FFlagExperienceGuidelinesRatingDisplayStore
	then require(parent.SocialCommon).Hooks.useGetFullRatingIcon
	else nil

local appendIarcRatingIcon = require(parent.SocialCommon).Components.appendIarcRatingIcon

local function CurrentlyPlaying(props)
	local tokens = useTokens()
	local profileJsonComponent = useProfileJsonComponent(Enums.Components.CurrentlyPlaying)
	local dispatch = useDispatch()

	local navigation = if FFlagProfileCurrentlyPlayingEDPFromCard or FFlagProfileCurrentlyPlayingEDPFromNameAndThumbnail
		then useNavigation()
		else nil

	local profileWrapperContext
	if FFlagProfileCurrentlyPlayingEDPFromCard or FFlagProfileCurrentlyPlayingEDPFromNameAndThumbnail then
		profileWrapperContext = useProfileWrapperContext()
	end

	local profileId = profileWrapperContext and profileWrapperContext.profileId

	local roactService =
		if FFlagProfilePlatformImproveGameDetailsAnalytics then useRoactService(RoactAnalyticsCommonGameEvents) else nil

	local localization
	if FFlagJoinabilityCTAContextCopy then
		localization = useLocalization({
			playTogether = TextKeys.PlayTogether,
			playTogetherSoon = TextKeys.PlayTogetherSoon,
		})
	end

	local universeId = profileJsonComponent.universeId
	local getFullRatingIcon
	local v

	if useGetFullRatingIcon ~= nil then
		getFullRatingIcon, v = useGetFullRatingIcon(if universeId ~= nil then tostring(universeId) else nil)
	end
	local size_1300 = tokens.Size.Size_1300

	React.useEffect(function()
		if not universeId then
			return
		end
		dispatch(NetworkingGames.GetExperiencesDetails.API({ tostring(universeId) })):catch(function(err)
			warn("CurrentlyPlaying: failed to fetch experience details for universeId", universeId, err)
		end)
	end, { universeId, dispatch })

	local result = useSelector(function(p)
		return getDeepValue(p, `ProfilePlatform.Games.byGameId.{tostring(universeId)}`)
	end)
	local rootPlaceId = result and result.rootPlaceId
	local name = result and result.name or ""

	local fn = if FFlagProfileCurrentlyPlayingEDPFromCard or FFlagProfileCurrentlyPlayingEDPFromNameAndThumbnail
		then React.useCallback(function(p: string)
			if rootPlaceId == nil then
				return
			end
			if FFlagProfilePlatformImproveGameDetailsAnalytics then
				roactService.reportOpenGameDetailFromProfileContext(
					rootPlaceId,
					tostring(universeId),
					AppPage.ProfilePlatform,
					profileId,
					p
				)
			end
			dispatch(OpenGameDetails(
				tostring(universeId),
				navigation,
				{ mountAsFullView = true, showBackButton = true }
			))
		end, {
			universeId,
			rootPlaceId,
			profileId,
			roactService,
			dispatch,
			navigation,
		})
		else nil

	local v2 = if FFlagProfileCurrentlyPlayingEDPFromCard
		then React.useCallback(function()
			fn("ProfilePlatformCurrentlyPlayingCard")
		end, { fn })
		else nil

	local v3 = if FFlagProfileCurrentlyPlayingEDPFromNameAndThumbnail
		then React.useCallback(function()
			fn("ProfilePlatformCurrentlyPlayingThumbnail")
		end, { fn })
		else nil

	local onActivated = if FFlagProfileCurrentlyPlayingEDPFromNameAndThumbnail
		then React.useCallback(function()
			fn("ProfilePlatformCurrentlyPlayingGameName")
		end, { fn })
		else nil

	local rbxThumb = if universeId then getRbxThumb(ThumbnailType.GameIcon, universeId, ThumbnailSize.Small) else nil

	local state, setState = React.useState(
		if rbxThumb then ContentProvider:GetAssetFetchStatus(rbxThumb) else Enum.AssetFetchStatus.None
	)
	React.useEffect(function()
		if not rbxThumb then
			return
		end
		local connection = ContentProvider:GetAssetFetchStatusChangedSignal(rbxThumb)
			:Connect(setState)
		return function()
			connection:Disconnect()
		end
	end, { rbxThumb })

	local deepValue = getDeepValue(
		profileJsonComponent,
		"ageRecommendation.ageRecommendationSummary.ageRecommendation.displayNameWithHeaderShort"
	)
	local flag = name == "" or state == Enum.AssetFetchStatus.Loading

	local text
	if FFlagJoinabilityCTAContextCopy and not flag then
		text = if profileJsonComponent.joinability == "Joinable"
			then localization.playTogether
			elseif profileJsonComponent.joinability == "NotJoinable" then localization.playTogetherSoon
			else nil
	end

	if not universeId then
		return nil
	end
	return React.createElement(HorizontalPageMargin, {
		size = UDim2.new(1, 0, 0, 0),
		backgroundTransparency = 1,
		layoutOrder = props.layoutOrder,
		useAutomaticSizing = true,
	}, {
		Content = React.createElement(
			View,
			{
				tag = "row align-y-center gap-medium size-full-0 auto-y padding-large stroke-standard stroke-default radius-medium bg-shift-100",
				onActivated = if FFlagProfileCurrentlyPlayingEDPFromCard and not flag then v2 else nil,

				stateLayer = if FFlagProfileCurrentlyPlayingEDPFromCard and not flag
					then { affordance = StateLayerAffordance.None }
					else nil,
			},
			appendIarcRatingIcon(
				{
					GameThumbnail = if not flag
						then React.createElement(Image, {
							tag = "radius-small aspect-1-1 size-1000-1000 auto-xy align-y-center",
							LayoutOrder = 1,
							Image = rbxThumb,
							onActivated = if FFlagProfileCurrentlyPlayingEDPFromNameAndThumbnail then v3 else nil,

							stateLayer = if FFlagProfileCurrentlyPlayingEDPFromNameAndThumbnail
								then { affordance = StateLayerAffordance.None }
								else nil,
						})
						else React.createElement(Skeleton, {
							LayoutOrder = 1,
							Size = UDim2.fromOffset(tokens.Size.Size_1000, tokens.Size.Size_1000),
							Radius = Radius.Small,
						}),
					TextStack = React.createElement(
						View,
						{ tag = "col align-y-center fill gap-xsmall auto-y content-default", LayoutOrder = 2 },
						{
							GameTitle = if not flag
								then (if FFlagProfileCurrentlyPlayingEDPFromNameAndThumbnail then React.createElement(View, {
									tag = "size-full-0 auto-y",
									LayoutOrder = 1,
									onActivated = onActivated,
									stateLayer = { affordance = StateLayerAffordance.None },
								}, {
									Label = React.createElement(Text, {
										tag = "emphasis size-full-0 auto-y text-title-medium text-align-x-left text-truncate-end",
										Text = name,
									}),
								}) else React.createElement(Text, {
									tag = "emphasis size-full-0 auto-y text-title-medium text-align-x-left text-truncate-end",
									Text = name,
									LayoutOrder = 1,
								}))
								else React.createElement(Skeleton, {
									Size = UDim2.new(
										0.7,
										0,
										0,
										tokens.Typography.TitleMedium.FontSize
									),
									Radius = Radius.Small,
									LayoutOrder = 1,
								}),
							AgeRecommendationText = if not flag
								then React.createElement(Text, {
									tag = "size-full-0 auto-y text-body-medium text-align-x-left text-truncate-end",
									Text = deepValue,
									LayoutOrder = 2,
								})
								else React.createElement(Skeleton, {
									Size = UDim2.new(
										0.5,
										0,
										0,
										tokens.Typography.BodyMedium.FontSize
									),
									Radius = Radius.Small,
									LayoutOrder = 2,
								}),
							JoinabilityStatusText = if text ~= nil
								then React.createElement(Text, {
									tag = "size-full-0 auto-y text-body-medium text-align-x-left text-truncate-end",
									Text = text,
									LayoutOrder = 3,
								})
								else nil,
						}
					),
				},
				if flag then nil else getFullRatingIcon,
				v,
				size_1300
			)
		),
	})
end

return CurrentlyPlaying