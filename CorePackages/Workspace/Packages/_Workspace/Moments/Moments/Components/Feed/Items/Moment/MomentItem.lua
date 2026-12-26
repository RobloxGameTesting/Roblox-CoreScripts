local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local AppComposition = require(parent.AppComposition)
local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local MomentsStoreTypes = require(parent.DataHydration.MomentsStoreTypes)
local MomentsTypes = require(parent.MomentsTypes)
local React = require(parent.React)
local ReactUtils = require(parent.ReactUtils)
local SharedFlags = require(parent.SharedFlags)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local Text = Foundation.Text
local View = Foundation.View

local useCompositionLayout = AppComposition.useCompositionLayout
local useDeviceInsets = MomentsCommon.Hooks.useDeviceInsets
local useTokens = Foundation.Hooks.useTokens

local GradientBackdrop = MomentsCommon.Components.GradientBackdrop

local momentLayout = require(script.Parent.momentLayout)
local MomentContext = require(script.Parent.MomentContext)
local MomentImpressionMemory = require(script.Parent.MomentImpressionMemory)
local useMomentsHost = require(Moments.MomentsHostContext).useMomentsHost
local AvatarActionBar = require(script.Parent.AvatarActionBar)
local CallToAction = require(script.Parent.CallToAction)
local Scrubber = require(script.Parent.Scrubber)
local TopContent = require(script.Parent.TopContent)
local VideoScrim = require(script.Parent.VideoScrim)
local PlaybackToggleIndicator = require(script.Parent.PlaybackToggleIndicator)
local MomentOverlayInsetContext = require(script.Parent.MomentOverlayInsetContext)
local MomentPushedFeedSafeAreaContext = require(script.Parent.MomentPushedFeedSafeAreaContext)
local ReactionEffectsContext = require(script.Parent.Reactions.ReactionEffectsContext)
local MomentGestureLayer = require(script.Parent.Reactions.MomentGestureLayer)
local ReactionExplosionLayer = require(script.Parent.Reactions.ReactionExplosionLayer)
local FFlagMomentsFeedAboveNavBar = require(Moments.Flags.FFlagMomentsFeedAboveNavBar)
local FFlagMomentsHideNavBarOnScroll = require(Moments.Flags.FFlagMomentsHideNavBarOnScroll)
local GetFFlagMomentsRenderPostAssets = require(parent.MomentsCommon.GetFFlagMomentsRenderPostAssets)
local FFlagMomentsAvatarLookTryOn = require(parent.SharedFlags).FFlagMomentsAvatarLookTryOn
local FFlagMomentsRenderAvatarPostsInFeed = SharedFlags.FFlagMomentsRenderAvatarPostsInFeed
local GetFFlagMomentsDisplayWakeLock = require(Moments.Flags.GetFFlagMomentsDisplayWakeLock)
local FFlagMomentsFixOverlayRemountImpressions = require(Moments.Flags.FFlagMomentsFixOverlayRemountImpressions)
local FFlagMomentsFeedMuteIxpEnabled = require(Moments.Flags.FFlagMomentsFeedMuteIxpEnabled)
local FFlagMomentsAvatarPostPlaybackIndicator = require(Moments.Flags.FFlagMomentsAvatarPostPlaybackIndicator)
local useFeedMuteExposure = require(Moments.Components.FeedMuteToggle.useFeedMuteExposure)
local getFeedMuteVariant = require(Moments.Components.FeedMuteToggle.getFeedMuteVariant)
local StaticMomentMuteToggle = require(script.Parent.StaticMomentMuteToggle)
local useDisplayWakeLock = require(Moments.Hooks.useDisplayWakeLock)
local useIsPlaying = require(Moments.Hooks.useIsPlaying)
local useMomentsSession = require(Moments.Stores.GetMomentsStore.MomentsSessionContext).useMomentsSession
local deriveMomentFromPost = require(Moments.Utils.deriveMomentFromPost)
local MomentsGetPostAssetStore = require(parent.DataHydration.MomentsGetPostAssetStore)
local FFlagMomentsComments = SharedFlags.FFlagMomentsComments
local VideoLiftContainer = if FFlagMomentsComments then require(script.Parent.VideoLift.VideoLiftContainer) else nil

local useCommentsChromeTransparency =
	if FFlagMomentsComments then require(script.Parent.useCommentsChromeTransparency) else nil

local useCommentsEvents = if FFlagMomentsComments then require(Moments.Components.Comments.useCommentsEvents) else nil

local function DisplayWakeLockEffect()
	local isPlaying = useIsPlaying()
	useDisplayWakeLock(isPlaying)
	return nil
end

local function OverlayInfoFrame(props)
	local tokens = useTokens()
	local momentOverlayInset = MomentOverlayInsetContext.useMomentOverlayInset()

	local momentOverlayInsetRatio
	if FFlagMomentsHideNavBarOnScroll then
		momentOverlayInsetRatio = MomentOverlayInsetContext.useMomentOverlayInsetRatio()
	end

	local horizontalPadding = props.horizontalPadding
	local verticalPadding = props.verticalPadding
	local safeAreaInsets = props.safeAreaInsets
	local left = if safeAreaInsets ~= nil then safeAreaInsets.left else 0
	local right = if safeAreaInsets ~= nil then safeAreaInsets.right else 0
	local bottom = if safeAreaInsets ~= nil then safeAreaInsets.bottom else 0

	local currentMomentOverlayInset = momentOverlayInset

	if FFlagMomentsFeedAboveNavBar then
		currentMomentOverlayInset = 0
	end
	local offset = math.max(verticalPadding, bottom) + currentMomentOverlayInset
	if momentOverlayInset > 0 then
		offset = tokens.Padding.Medium + currentMomentOverlayInset
	end
	local bottom2 = UDim.new(0, offset)

	if momentOverlayInsetRatio ~= nil and momentOverlayInset > 0 then
		bottom2 = MomentOverlayInsetContext.mapSlidingInsetPadding(
			momentOverlayInsetRatio,
			momentOverlayInset,
			tokens.Padding.Medium
		)
	end

	local padding = {
		top = UDim.new(0, verticalPadding),
		left = UDim.new(0, math.max(horizontalPadding, left)),
		right = UDim.new(0, math.max(horizontalPadding, right)),
		bottom = bottom2,
	}
	return React.createElement(View, {
		tag = "col align-x-center align-y-bottom gap-large position-bottom-center anchor-bottom-center size-full-0 auto-y",
		testId = "--moments-info-frame-overlay",
		padding = padding,
		sizeConstraint = { MaxSize = props.maxSize },
		onAbsoluteSizeChanged = props.onAbsoluteSizeChanged,
		ZIndex = 2,
	}, props.children)
end

local function MomentItem(props)
	local tokens = useTokens()
	local compositionLayout = useCompositionLayout()
	local deviceInsets = useDeviceInsets()
	local nextOrder = ReactUtils.createNextOrder()
	local momentPushedFeedSafeArea = MomentPushedFeedSafeAreaContext.useMomentPushedFeedSafeArea()
	local safeAreaInsets = if momentPushedFeedSafeArea ~= nil then momentPushedFeedSafeArea else deviceInsets
	local margin = compositionLayout.margin
	local moment = props.moment
	local data = props.data
	local dataVersion
	local surface = props.mediaSurface
	local isStaticMedia = FFlagMomentsRenderAvatarPostsInFeed and props.isStaticMedia == true
	local isWorkspaceRendered = FFlagMomentsRenderAvatarPostsInFeed and props.isWorkspaceRendered == true
	if GetFFlagMomentsRenderPostAssets() then
		local postAssetId =
			if props.moment ~= nil and props.moment.postAsset ~= nil then props.moment.postAsset.postAssetId else nil

		local computed = React.useMemo(function()
			return Signals.createComputed(function(p)
				if postAssetId == nil then
					return nil
				end
				return MomentsGetPostAssetStore(false).getCachedPostAsset(postAssetId).data(p)
			end)
		end, { postAssetId or false })
		local signalState = SignalsReact.useSignalState(computed)
		local momentFromPost = React.useMemo(function()
			if props.moment == nil or signalState == nil then
				return nil
			end
			return deriveMomentFromPost(props.moment, signalState)
		end, { props.moment, signalState or false })
		moment = momentFromPost or props.moment
		if moment ~= nil and props.renderMediaSurface ~= nil then
			surface = props.renderMediaSurface(moment)
		end
		data = React.useMemo(function()
			if momentFromPost == nil then
				return props.data
			end
			local clone = table.clone(props.data)
			clone.description = momentFromPost.metadata.description or clone.description
			if clone.kind == "experience" then
				clone.placeId = momentFromPost.metadata.placeId or clone.placeId
				clone.universeId = momentFromPost.metadata.universeId or clone.universeId
				if FFlagMomentsAvatarLookTryOn then
					clone.outfitId = momentFromPost.metadata.outfitId or clone.outfitId
				end
				if momentFromPost.metadata.hasAuthoritativePartnerUploadType then
					clone.isSponsored = momentFromPost.metadata.partnerUploadType == "influencer"
				end
			end
			local v = clone.description ~= props.data.description
				or clone.kind == "experience"
					and props.data.kind == "experience"
					and (
						clone.placeId ~= props.data.placeId
						or clone.universeId ~= props.data.universeId
						or clone.isSponsored ~= props.data.isSponsored
						or FFlagMomentsAvatarLookTryOn and clone.outfitId ~= props.data.outfitId
					)

			return if v then clone else props.data
		end, { props.data, signalState or false })
		dataVersion = if data ~= props.data then `post:{postAssetId}` else nil
	end

	local v = false
	if FFlagMomentsAvatarLookTryOn then
		local openAvatarLookTryOn = useMomentsHost().openAvatarLookTryOn
		local id
		if data.kind == "experience" then
			id = data.outfitId
		elseif
			FFlagMomentsRenderAvatarPostsInFeed
			and data.kind == "avatar"
			and data.outfit.source.type == "outfit"
		then
			id = data.outfit.source.id
		end

		local id2
		if FFlagMomentsRenderAvatarPostsInFeed and data.kind == "avatar" and data.outfit.source.type == "look" then
			id2 = data.outfit.source.id
		end

		local flag = openAvatarLookTryOn ~= nil and id ~= nil and id > 0
		v = flag or openAvatarLookTryOn ~= nil and id2 ~= nil
	end

	if FFlagMomentsComments and VideoLiftContainer ~= nil and surface ~= nil then
		surface = React.createElement(VideoLiftContainer, { feedItemId = data.feedItemId }, surface)
	end

	local groupTransparency
	if FFlagMomentsComments and useCommentsChromeTransparency ~= nil then
		groupTransparency = useCommentsChromeTransparency(data.feedItemId)
	end

	if FFlagMomentsFeedMuteIxpEnabled and SharedFlags.FFlagEnableArgus then
		useFeedMuteExposure()
	end

	local onOpenComments
	if FFlagMomentsComments and useCommentsEvents ~= nil then
		local momentsSession = useMomentsSession()

		onOpenComments = useCommentsEvents(
			if moment ~= nil then moment.recommendationMetadata else nil,
			momentsSession.getMomentsSessionId,
			data.contentType
		)
	end

	local size, setSize = React.useBinding(UDim2.fromScale(1, 0))

	local v2 = 2 * tokens.Padding.XLarge
	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setSize(UDim2.new(1, 0, 0, guiObject.AbsoluteSize.Y + v2))
	end, { v2 })

	local children = {
		TopContent = React.createElement(TopContent, {
			LayoutOrder = nextOrder(),
			moment = moment,
			onOpenComments = onOpenComments,
		}),
		Scrubber = if isStaticMedia then nil else React.createElement(Scrubber, {
			LayoutOrder = nextOrder(),
		}),
		CallToAction = if FFlagMomentsRenderAvatarPostsInFeed and data.kind == "avatar" and not v
			then nil
			else React.createElement(if v then AvatarActionBar else CallToAction, {
				LayoutOrder = nextOrder(),
			}),
	}

	local BOTTOM_UI_MAX_SIZE = momentLayout.BOTTOM_UI_MAX_SIZE

	local infoFrame = React.createElement(OverlayInfoFrame, {
		horizontalPadding = margin,
		verticalPadding = tokens.Padding.XLarge,
		safeAreaInsets = safeAreaInsets,
		maxSize = BOTTOM_UI_MAX_SIZE,
		onAbsoluteSizeChanged = onAbsoluteSizeChanged,
	}, children)

	local children2 = React.createElement(MomentContext.Provider, {
		data = data,
		dataVersion = dataVersion,
	}, {
		Root = React.createElement(View, {
			LayoutOrder = props.layoutOrder,
			backgroundStyle = if isWorkspaceRendered then { Transparency = 1 } else nil,

			tag = {
				["size-full clip"] = true,
				["bg-surface-0"] = not isWorkspaceRendered,
			},
			testId = "--moments-item-root",
		}, {
			Video = React.createElement(
				View,
				{ tag = "size-full", testId = "--moments-item-video", ZIndex = 1 },
				{
					Surface = if surface ~= nil
						then surface
						else React.createElement(
							View,
							{ tag = "size-full bg-surface-100" },
							{
								Label = React.createElement(Text, {
									tag = "size-full text-body-large text-align-x-center text-align-y-center content-emphasis",
									Text = "[ video ]",
								}),
							}
						),

					Scrim = React.createElement(VideoScrim, { ZIndex = 2 }),

					GestureLayer = React.createElement(MomentGestureLayer, { ZIndex = 3 }),
				}
			),

			Overlay = React.createElement(View, {
				tag = "position-bottom-center anchor-bottom-center size-full-0 auto-y",
				testId = "--moments-item-overlay",
				ZIndex = 2,
				GroupTransparency = groupTransparency,
			}, {
				Backdrop = React.createElement(GradientBackdrop, {
					color3 = tokens.Color.Common.Scrim.Color3,
					rotation = 270,
					size = size,
				}),

				InfoFrame = infoFrame,
			}),

			PlaybackIndicator = if isStaticMedia and not FFlagMomentsAvatarPostPlaybackIndicator
				then (if getFeedMuteVariant() == "PlayButton" then React.createElement(StaticMomentMuteToggle) else nil)
				else React.createElement(PlaybackToggleIndicator),

			ReactionExplosionLayer = React.createElement(ReactionExplosionLayer),
		}),

		DisplayWakeLock = if GetFFlagMomentsDisplayWakeLock() and not isStaticMedia
			then React.createElement(DisplayWakeLockEffect)
			else nil,
	})

	if FFlagMomentsFixOverlayRemountImpressions then
		children2 = React.createElement(MomentImpressionMemory.Provider, nil, children2)
	end

	return React.createElement(ReactionEffectsContext.Provider, nil, children2)
end

return MomentItem