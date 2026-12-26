local UserInputService = game:GetService("UserInputService")

local MediaGallery = script:FindFirstAncestor("MediaGallery")
local parent = MediaGallery.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local useCursor = Foundation.Hooks.useCursor
local CursorType = Foundation.Enums.CursorType
local AppCommonLib = require(parent.AppCommonLib)
local Signal = AppCommonLib.Signal

local FFlagLuaAppMediaGalleryGamepadSupport = require(parent.SharedFlags).FFlagLuaAppMediaGalleryGamepadSupport
local FFlagLuaAppEdpMomentVideo = require(parent.SharedFlags).FFlagLuaAppEdpMomentVideo
local FFlagLuaAppVideoPlayerTrimAndMusic = require(parent.SharedFlags).FFlagLuaAppVideoPlayerTrimAndMusic

local Responsive = require(parent.Responsive)
local useBreakpointXOrSmaller = Responsive.useBreakpointXOrSmaller
local useLastInput = Responsive.useLastInput

local FFlagLuaAppMediaGalleryHideScrollArrowsOnTouch = require(parent.SharedFlags).FFlagLuaAppMediaGalleryHideScrollArrowsOnTouch

local FFlagLuaAppMediaGalleryPageIndicatorOpacity = require(parent.SharedFlags).FFlagLuaAppMediaGalleryPageIndicatorOpacity

local useGamepadSupports = require(parent.RoactUtils).Hooks.useGamepadSupports

local defineFastFlag = game:DefineFastFlag("LuaAppMediaGalleryGamepadSupportsPagingIcons", false)

local v = if FFlagLuaAppMediaGalleryGamepadSupport
	then { Enum.KeyCode.ButtonL2, Enum.KeyCode.ButtonR2 }
	else { Enum.KeyCode.ButtonL1, Enum.KeyCode.ButtonR1 }

local list = { Enum.KeyCode.ButtonR3 }

local CollectionViews = require(parent.CollectionViews)
local CarouselScrollButtons = CollectionViews.CarouselScrollButtons

local VideoUtils = require(parent.VideoUtils)
local VideoPlaybackCoordinator = VideoUtils.VideoPlaybackCoordinator
local RoundIconButton = VideoUtils.RoundIconButton

local enableAudioPlaybackInApp = require(parent.MediaPlayback).enableAudioPlaybackInApp

local MediaGalleryPageIndicators = require(MediaGallery.MediaGalleryPageIndicators)
local MediaGalleryConstants = require(MediaGallery.MediaGalleryConstants)
local MediaGalleryTypes = require(MediaGallery.MediaGalleryTypes)
local MediaGalleryImageItem = require(MediaGallery.MediaGalleryImageItem)
local MediaGalleryVideoItem = require(MediaGallery.MediaGalleryVideoItem)
local isYouTubeVideo = require(MediaGallery.isYouTubeVideo)
local isValidIdentifier = require(MediaGallery.isValidIdentifier)

local useSnapScroll = require(MediaGallery.Hooks.useSnapScroll)
local useAutoAdvance = require(MediaGallery.Hooks.useAutoAdvance)
local useTouchDragScroll = require(MediaGallery.Hooks.useTouchDragScroll)
local useCarouselGamepadInput = require(MediaGallery.Hooks.useCarouselGamepadInput)
local isAudioPlaybackAllowedForDevice = require(MediaGallery.isAudioPlaybackAllowedForDevice)

local FFlagLuaAppVideoLoadFailureFallback = require(parent.SharedFlags).FFlagLuaAppVideoLoadFailureFallback

local SLIDING_WINDOW_SIZE = MediaGalleryConstants.SLIDING_WINDOW_SIZE

local function getVisibleIndices(len: number, currentIndex: number)
	local visibleIndices = {}
	for i = 1, SLIDING_WINDOW_SIZE do
		local v = currentIndex + i - math.floor(SLIDING_WINDOW_SIZE / 2) - 1
		if v >= 1 and v <= len then
			table.insert(visibleIndices, v)
		end
	end
	return visibleIndices
end

local function MediaGalleryCarousel(props)
	local tokens = useTokens()
	local itemPadding = props.itemPadding or tokens.Padding.Medium
	local aspectRatio = props.aspectRatio or MediaGalleryConstants.ITEM_ASPECT_RATIO
	local cornerRadius = props.cornerRadius or tokens.Radius.Medium
	local len = #props.items

	local result = React.useMemo(function(): boolean
		for _, item in props.items do
			if isValidIdentifier(item.videoId) and not isYouTubeVideo(item.assetTypeId) then
				return true
			end
		end
		return false
	end, { props.items })

	React.useEffect(function()
		if result and isAudioPlaybackAllowedForDevice() then
			task.delay(0, enableAudioPlaybackInApp)
		end
	end, { result })

	local onScrollComplete = React.useCallback(function(p: number, flag: boolean?)
		if props.onMediaChanged then
			props.onMediaChanged(p, flag)
		end
	end, { props.onMediaChanged })

	local snapScroll = useSnapScroll({
		itemCount = len,
		itemPadding = itemPadding,
		springConfig = MediaGalleryConstants.SPRING_CONFIG,
		targetIndex = props.startIndex,
		onScrollComplete = onScrollComplete,
	})

	local visibleIndices = getVisibleIndices(len, snapScroll.currentIndex)

	local signal = React.useMemo(function()
		return Signal.new()
	end, {})
	local signal2 = React.useMemo(function()
		return Signal.new()
	end, {})
	local isMuted, setIsMuted = React.useState(true)

	local isVideoActive, setIsVideoActive = React.useState(false)

	local videoPlaybackCoordinator = React.useMemo(function()
		return VideoPlaybackCoordinator.new()
	end, {})
	local videoPlaybackCoordinator2 = props.videoPlaybackCoordinator or videoPlaybackCoordinator

	local state
	local setState
	local state2
	local setState2
	local callback
	local callback2
	if FFlagLuaAppMediaGalleryGamepadSupport then
		state, setState = React.useState(false)

		callback = React.useCallback(function(flag: boolean)
			setState(flag)
		end, {})

		state2, setState2 = React.useState(false)

		callback2 = React.useCallback(function(flag: boolean)
			setState2(flag)
		end, {})

		React.useEffect(function()
			if not isVideoActive then
				setState(false)
				setState2(false)
			end
		end, { isVideoActive })
	end
	local scrollRight = React.useCallback(function()
		snapScroll.scrollInDirection("Right", true)
	end, { snapScroll.scrollInDirection })

	local autoAdvance = useAutoAdvance({
		enabled = props.autoAdvanceEnabled ~= false,
		intervalSeconds = props.autoAdvanceIntervalSeconds,
		galleryRef = snapScroll.scrollingFrameRef,
		isMediaGalleryOccluded = props.isMediaGalleryOccluded,
		isAutoAdvanceTimerSuspended = isVideoActive,
		scrollRight = scrollRight,
	})

	local callback3 = React.useCallback(function(a, b)
		autoAdvance.resetProgress()
		snapScroll.scrollInDirection(a, b)
	end, { autoAdvance.resetProgress, snapScroll.scrollInDirection })

	local callback4
	if FFlagLuaAppVideoLoadFailureFallback then
		callback4 = React.useCallback(function()
			callback3("Right", true)
		end, { callback3 })
	end

	local breakpointXOrSmaller = useBreakpointXOrSmaller(Responsive.Keys.Small)

	local size_200 = tokens.Size.Size_200

	local size_ = if breakpointXOrSmaller then tokens.Size.Size_400 else tokens.Size.Size_700
	local gradientOverlayHeight = props.gradientOverlayHeight or size_200 + size_ + tokens.Size.Size_1000

	local videoAnalyticsContext = React.useMemo(function()
		local analyticsSource = props.analyticsSource or "MediaGallery"
		local analyticsSourceId = props.analyticsSourceId

		return {
			videoAnalyticsData = {
				source = analyticsSource,
				sourceId = analyticsSourceId or nil,
			},

			getPlaybackSessionId = function()
				return videoPlaybackCoordinator2.currentPlaybackSessionId
			end,
		}
	end, { props.analyticsSource, props.analyticsSourceId, videoPlaybackCoordinator2 })

	local onFullscreenToggle = if props.fullscreenEnabled ~= false then props.onFullscreenToggle else nil

	local callback5 = React.useCallback(function()
		if onFullscreenToggle then
			onFullscreenToggle(snapScroll.currentIndex)
		end
	end, { onFullscreenToggle, snapScroll.currentIndex })

	local lastInput = useLastInput()

	local v2
	if FFlagLuaAppMediaGalleryGamepadSupport and AppCommonLib.isSpatial() then
		v2 = Responsive.Input.Pointer
	else
		v2 = lastInput
	end
	local isDirectional = v2 == Responsive.Input.Directional
	local gamepadSupports = false
	if defineFastFlag then
		gamepadSupports = useGamepadSupports(v, v2)
	end

	local v3 = if defineFastFlag then isDirectional and gamepadSupports else isDirectional

	local isPointer
	if FFlagLuaAppMediaGalleryHideScrollArrowsOnTouch then
		isPointer = v2 == Responsive.Input.Pointer
			or v2 == Responsive.Input.Touch and props.isFullscreen == true
			or defineFastFlag and isDirectional and not gamepadSupports
	else
		isPointer = v2 == Responsive.Input.Pointer or defineFastFlag and not gamepadSupports
	end

	local v4 = false
	if FFlagLuaAppMediaGalleryGamepadSupport then
		local gamepadSupports2 = useGamepadSupports(list, lastInput)
		v4 = isDirectional and gamepadSupports2
	end

	local callback6 = React.useCallback(function()
		callback3("Left")
	end, { callback3 })

	local callback7 = React.useCallback(function()
		callback3("Right")
	end, { callback3 })

	local cursor = useCursor(CursorType.Invisible)

	local callback8 = React.useCallback(function()
		if isVideoActive then
			signal:fire()
		end
	end, { isVideoActive, signal })

	local ref = useCarouselGamepadInput({
		isFullscreen = props.isFullscreen,
		isVideoActive = isVideoActive,
		isVideoPlaying = if FFlagLuaAppMediaGalleryGamepadSupport then state else nil,
		isVideoReady = if FFlagLuaAppMediaGalleryGamepadSupport then state2 else nil,
		isMuted = isMuted,
		toggleMuteSignal = signal2,
		onFullscreenToggle = callback5,
		scrollLeft = callback6,
		scrollRight = callback7,
	})

	useTouchDragScroll(
		snapScroll.scrollingFrameRef,
		if FFlagLuaAppMediaGalleryHideScrollArrowsOnTouch then callback3 else snapScroll.scrollInDirection
	)

	local children = {
		Layout = React.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, itemPadding),
		}),
	}
	for _, visibleIndex in visibleIndices do
		local item = props.items[visibleIndex]
		if item then
			local content

			if isValidIdentifier(item.videoId) and not isYouTubeVideo(item.assetTypeId) then
				local itemProps = {
					videoId = item.videoId,
					videoAccessContext = if FFlagLuaAppEdpMomentVideo then item.videoAccessContext else nil,
					trimStartTime = if FFlagLuaAppVideoPlayerTrimAndMusic then item.trimStartTime else nil,
					trimEndTime = if FFlagLuaAppVideoPlayerTrimAndMusic then item.trimEndTime else nil,
					musicAssetId = if FFlagLuaAppVideoPlayerTrimAndMusic then item.musicAssetId else nil,
					musicStartTime = if FFlagLuaAppVideoPlayerTrimAndMusic then item.musicStartTime else nil,
					attributionComponent = if FFlagLuaAppEdpMomentVideo then item.attributionComponent else nil,
					thumbnail = item.imageId,
					Size = UDim2.fromScale(1, 1),
					itemIndex = visibleIndex,
					overlay = item.overlay,
					currentIndex = snapScroll.currentIndex,
					videoPlaybackCoordinator = videoPlaybackCoordinator2,
					toggleVideoPlaybackSignal = signal,
					toggleMuteSignal = signal2,
					onVideoEnded = autoAdvance.onVideoEnded,
					onVideoLoadFailed = if FFlagLuaAppVideoLoadFailureFallback then callback4 else nil,
					onVideoProgressChanged = autoAdvance.onVideoProgressChanged,
					onMutedChanged = setIsMuted,
					onPlayingChanged = if FFlagLuaAppMediaGalleryGamepadSupport then callback else nil,
					onVideoReadyChanged = if FFlagLuaAppMediaGalleryGamepadSupport then callback2 else nil,
					setIsVideoActive = setIsVideoActive,
					isFullscreen = props.isFullscreen,
					isMediaGalleryOccluded = props.isMediaGalleryOccluded,
					videoAnalytics = props.videoAnalytics,
					videoAnalyticsContext = videoAnalyticsContext,
					videoDwellTimeHundredthsSec = props.videoDwellTimeHundredthsSec,
					videoVisiblePercent = props.videoVisiblePercent,
					autoplay = props.autoplay,
					muted = props.muted,
					looped = props.looped,
					showPlayButton = props.showPlayButton,
					showProgressBar = props.showProgressBar,
					cornerRadius = cornerRadius,
					onMediaResolved = if visibleIndex == 1 then props.onMediaResolved else nil,
				}
				if item.itemProps then
					for k, itemProp in item.itemProps do
						itemProps[k] = itemProp
					end
				end
				content = React.createElement(MediaGalleryVideoItem, itemProps)
			else
				local itemProps = {
					imageId = item.imageId,
					isYouTubeVideo = isYouTubeVideo(item.assetTypeId),
					videoHash = item.videoHash,
					videoTitle = item.videoTitle,
					Size = UDim2.fromScale(1, 1),
					itemIndex = visibleIndex,
					overlay = item.overlay,
					cornerRadius = cornerRadius,
					showGradient = props.showGradient,
					onYouTubeVideoPlay = props.onYouTubeVideoPlay,
					gradientOverlayHeight = gradientOverlayHeight,
					onMediaResolved = if visibleIndex == 1 then props.onMediaResolved else nil,
				}
				if item.itemProps then
					for k, itemProp in item.itemProps do
						itemProps[k] = itemProp
					end
				end
				content = React.createElement(MediaGalleryImageItem, itemProps)
			end

			children["Item" .. visibleIndex] = React.createElement("Frame", {
				LayoutOrder = visibleIndex,
				Size = snapScroll.absoluteSizeBinding:map(function(vector2: Vector2)
					return UDim2.new(1, 0, 0, vector2.X / aspectRatio)
				end),
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
			}, { Content = content })
		end
	end
	local size_500 = tokens.Size.Size_500
	local size_350 = tokens.Size.Size_350

	return {
		Carousel = React.createElement("TextButton", {
			BackgroundTransparency = 1,
			Size = props.Size or UDim2.fromScale(1, 1),
			AnchorPoint = props.AnchorPoint,
			Position = props.Position,
			ref = ref,
			AutoButtonColor = false,
			Text = "",
			[React.Event.Activated] = callback8,
			SelectionBehaviorRight = Enum.SelectionBehavior.Stop,
			SelectionImageObject = if props.isFullscreen then cursor else nil,
			SelectionGroup = true,
		}, {
			ScrollingFrame = React.createElement("ScrollingFrame", {
				Selectable = false,
				BackgroundTransparency = 1,
				AnchorPoint = Vector2.new(0, 0.5),
				Position = UDim2.fromScale(0, 0.5),
				Size = snapScroll.absoluteSizeBinding:map(function(vector2: Vector2)
					return UDim2.new(1, 0, 0, vector2.X / aspectRatio)
				end),
				AutomaticCanvasSize = Enum.AutomaticSize.XY,
				CanvasPosition = snapScroll.canvasPosition,
				ScrollingEnabled = false,
				ScrollBarImageTransparency = 1,
				ScrollBarThickness = 0,
				ScrollingDirection = Enum.ScrollingDirection.X,
				ClipsDescendants = true,
				ZIndex = 1,
				[React.Change.AbsoluteSize] = snapScroll.onAbsoluteSizeChanged,
				ref = snapScroll.scrollingFrameRef,
			}, children),

			PageIndicators = if len > 1 and props.showPageIndicators ~= false and not props.isFullscreen
				then React.createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 1),
					AutomaticSize = Enum.AutomaticSize.X,
					BackgroundTransparency = 1,
					Size = UDim2.fromOffset(0, tokens.Size.Size_200),
					Position = UDim2.new(0.5, 0, 1, -size_),
					ZIndex = 2,
				}, {
					UIListLayout = React.createElement("UIListLayout", {
						SortOrder = Enum.SortOrder.LayoutOrder,
						FillDirection = Enum.FillDirection.Horizontal,
						Padding = UDim.new(0, size_350),
						VerticalAlignment = Enum.VerticalAlignment.Center,
					}),
					PageLeftGamepadIcon = if v3
						then React.createElement("ImageLabel", {
							BackgroundTransparency = 1,
							LayoutOrder = -1,
							Image = UserInputService:GetImageForKeyCode(
								if FFlagLuaAppMediaGalleryGamepadSupport then Enum.KeyCode.ButtonL2 else Enum.KeyCode.ButtonL1
							),
							ImageTransparency = if snapScroll.currentIndex <= 1 then 0.5 else nil,
							Size = UDim2.fromOffset(size_500, size_500),
						})
						else nil,

					Indicators = React.createElement(MediaGalleryPageIndicators, {
						numberOfItems = len,
						startIndex = props.startIndex or 1,
						currentItemProgressBinding = if FFlagLuaAppMediaGalleryPageIndicatorOpacity and props.autoAdvanceEnabled == false and not isVideoActive
							then nil
							else autoAdvance.progressBinding,
						mediaGalleryScrolledSignal = snapScroll.scrolledSignal,
						useSpring = true,
						springConfig = MediaGalleryConstants.SPRING_CONFIG,
					}),
					PageRightGamepadIcon = if v3
						then React.createElement("ImageLabel", {
							BackgroundTransparency = 1,
							LayoutOrder = 2,
							Image = UserInputService:GetImageForKeyCode(
								if FFlagLuaAppMediaGalleryGamepadSupport then Enum.KeyCode.ButtonR2 else Enum.KeyCode.ButtonR1
							),
							ImageTransparency = if snapScroll.currentIndex >= len then 0.5 else nil,
							Size = UDim2.fromOffset(size_500, size_500),
						})
						else nil,
				})
				else nil,

			ScrollButtons = if isPointer and not props.isMediaGalleryOccluded
				then React.createElement(CarouselScrollButtons, {
					AnchorPoint = Vector2.new(0.5, 0),
					Position = UDim2.fromScale(0.5, 0),
					Size = UDim2.new(1, if props.isFullscreen then 0 else tokens.Size.Size_1000, 1, 0),
					buttonOffsetFromEdge = if props.isFullscreen then tokens.Size.Size_500 else nil,
					ZIndex = 10,
					leftScrollingEnabled = snapScroll.currentIndex > 1,
					rightScrollingEnabled = snapScroll.currentIndex < len,
					handleScrollLeft = callback6,
					handleScrollRight = callback7,
				})
				else nil,

			FullscreenButton = if onFullscreenToggle and (not FFlagLuaAppMediaGalleryGamepadSupport or not v4)
				then React.createElement(RoundIconButton, {
					icon = props.isFullscreen and "two-arrows-to-center" or "two-arrows-from-center",
					onActivated = callback5,
					AnchorPoint = Vector2.new(1, 0),
					Position = UDim2.new(1, -tokens.Size.Size_500, 0, tokens.Size.Size_500),
					ZIndex = 4,
					Selectable = false,
				})
				else nil,

			CarouselOverlay = if props.overlay
				then React.createElement("Frame", {
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					ZIndex = 15,
				}, { Overlay = props.overlay })
				else nil,

			SizeConstraint = React.createElement("UISizeConstraint", {
				MinSize = snapScroll.absoluteSizeBinding:map(function(vector2: Vector2)
					return Vector2.new(0, vector2.X / aspectRatio)
				end),
			}),
		}),
	}
end

return React.memo(MediaGalleryCarousel)