local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local View = Foundation.View

local AppBlox = require(parent.AppBlox)
local DetailsPageLayoutContext = AppBlox.DetailsPageLayout.DetailsPageLayoutContext

local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local sendMediaGalleryFullscreenEvent = DiscoveryAnalytics.Events.sendMediaGalleryFullscreenEvent

local VideoUtils = require(parent.VideoUtils)

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusNavigableSurfaceWrapper = FocusNavigationUtils.FocusNavigableSurfaceWrapper
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiFocusTags = SduiSharedUtilities.SduiFocusTags
local useOnNavigateBack = SduiSharedUtilities.useOnNavigateBack
local MediaGallery = require(parent.MediaGallery)
local MediaGalleryCarousel = MediaGallery.MediaGalleryCarousel
local MediaGalleryConstants = MediaGallery.MediaGalleryConstants
local isValidIdentifier = MediaGallery.isValidIdentifier
local isYouTubeVideo = MediaGallery.isYouTubeVideo

local ITEM_ASPECT_RATIO = MediaGalleryConstants.ITEM_ASPECT_RATIO

local function useMediaGalleryFullscreen(data)
	local detailsPageLayout = React.useContext(DetailsPageLayoutContext)
	local setFullscreenContent = detailsPageLayout.setFullscreenContent
	local setOnExitFullscreenOverlay = detailsPageLayout.setOnExitFullscreenOverlay

	local isFullscreen, setIsFullscreen = React.useState(false)
	local state, setState = React.useState(1)

	local ref = React.useRef(1)

	local ref2 = React.useRef(nil)
	local callback = React.useCallback(function()
		if ref2.current then
			ref2.current(ref.current)
		end
	end, {})
	local ref3 = useOnNavigateBack(callback)

	local onMediaChanged = React.useCallback(function(current: number, flag: boolean?)
		ref.current = current
		if data.onFullscreenMediaChanged then
			data.onFullscreenMediaChanged(current, flag)
		end
	end, { data.onFullscreenMediaChanged })

	local ref4 = React.useRef(setFullscreenContent)
	ref4.current = setFullscreenContent
	local ref5 = React.useRef(setOnExitFullscreenOverlay)
	ref5.current = setOnExitFullscreenOverlay

	React.useEffect(function()
		return function()
			if ref4.current then
				ref4.current(nil)
			end
			if ref5.current then
				ref5.current(nil)
			end
		end
	end, {})

	local callback2 = React.useCallback(
		function(key: number)
			ref2.current = nil
			setState(key)
			if setFullscreenContent then
				setFullscreenContent(nil)
			end
			if setOnExitFullscreenOverlay then
				setOnExitFullscreenOverlay(nil)
			end
			setIsFullscreen(false)
			local filteredItem = data.filteredItems[key]
			local validIdentifier = filteredItem ~= nil
				and (isValidIdentifier(filteredItem.videoId) or isYouTubeVideo(filteredItem.assetTypeId))
			sendMediaGalleryFullscreenEvent(
				data.eventIngest,
				data.mediaGalleryAnalyticsContext,
				"mediaGalleryExitFullscreen",
				data.placeId,
				data.universeId,
				key,
				validIdentifier
			)
		end,
		{
			setFullscreenContent,
			setOnExitFullscreenOverlay,
			data.filteredItems,
			data.eventIngest,
			data.placeId,
			data.universeId,
			data.mediaGalleryAnalyticsContext,
		}
	)

	local callback3 = React.useCallback(function()
		if ref2.current then
			ref2.current(ref.current)
		end
	end, {})

	local onFullscreenToggle = React.useCallback(
		function(key: number)
			if data.fullscreenEnabled == false or not setFullscreenContent then
				return
			end
			ref2.current = callback2
			setState(key)
			ref.current = key
			setIsFullscreen(true)
			if setOnExitFullscreenOverlay then
				setOnExitFullscreenOverlay(function()
					return callback3
				end)
			end

			local binding, fn = React.createBinding(UDim2.fromOffset(0, 0))

			local content = React.createElement(View, {
				tag = "size-full bg-surface-0",
				onAbsoluteSizeChanged = function(guiObject)
					local x = guiObject.AbsoluteSize.X
					local yOffset = guiObject.AbsoluteSize.Y
					local xOffset = math.floor(yOffset * ITEM_ASPECT_RATIO)
					if xOffset > x then
						xOffset = x
						yOffset = math.floor(xOffset / ITEM_ASPECT_RATIO)
					end
					fn(UDim2.fromOffset(xOffset, yOffset))
				end,
			}, {
				MediaGallery = React.createElement(MediaGalleryCarousel, {
					items = data.filteredItems,
					Size = binding,
					AnchorPoint = Vector2.new(0.5, 0.5),
					Position = UDim2.fromScale(0.5, 0.5),
					itemPadding = 0,
					startIndex = key,
					isFullscreen = true,
					showGradient = false,
					showPlayButton = true,
					showProgressBar = true,
					onYouTubeVideoPlay = data.onYouTubeVideoPlay,
					onFullscreenToggle = callback2,
					onMediaChanged = onMediaChanged,
					videoPlaybackCoordinator = data.videoPlaybackCoordinator,
					videoAnalytics = data.videoAnalytics,
					analyticsSourceId = data.universeId,
					cornerRadius = data.cornerRadius,
					overlay = data.overlay,
				}),
			})

			setFullscreenContent(React.createElement(FocusNavigableSurfaceWrapper, {
				surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
				isIsolated = true,
			}, {
				NavigateBackFrame = React.createElement("Frame", {
					ref = ref3,
					Size = UDim2.fromScale(1, 1),
					BackgroundTransparency = 1,
					[React.Tag] = SduiFocusTags.SuppressBindings,
				}, { Content = content }),
			}))

			local filteredItem = data.filteredItems[key]
			local validIdentifier = filteredItem ~= nil
				and (isValidIdentifier(filteredItem.videoId) or isYouTubeVideo(filteredItem.assetTypeId))
			sendMediaGalleryFullscreenEvent(
				data.eventIngest,
				data.mediaGalleryAnalyticsContext,
				"mediaGalleryEnterFullscreen",
				data.placeId,
				data.universeId,
				key,
				validIdentifier
			)
		end,
		{
			data.fullscreenEnabled,
			setFullscreenContent,
			setOnExitFullscreenOverlay,
			callback3,
			data.filteredItems,
			data.universeId,
			callback2,
			data.onYouTubeVideoPlay,
			data.videoPlaybackCoordinator,
			data.videoAnalytics,
			onMediaChanged,
			data.cornerRadius,
			data.overlay,
			data.eventIngest,
			data.placeId,
			data.mediaGalleryAnalyticsContext,
			ref3,
		}
	)

	local previewStartIndex = math.clamp(state, 1, math.max(1, #data.filteredItems))

	return {
		isFullscreen = isFullscreen,
		onFullscreenToggle = onFullscreenToggle,
		previewStartIndex = previewStartIndex,
	}
end

return useMediaGalleryFullscreen