local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local React = require(parent.React)

local VideoUtils = require(parent.VideoUtils)
local VideoPlaybackCoordinator = VideoUtils.VideoPlaybackCoordinator

local SduiCoreSystem = require(parent.SduiCoreSystem)
local getSduiComponentWrapper = SduiCoreSystem.getSduiComponentWrapper

local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)

local sendMediaGalleryMediaChanged = DiscoveryAnalytics.Events.sendMediaGalleryMediaChanged
local openYouTubeVideoEvent = DiscoveryAnalytics.Events.openYouTubeVideoEvent

local MediaGallery = require(parent.MediaGallery)
local MediaGalleryCarousel = MediaGallery.MediaGalleryCarousel
local isValidIdentifier = MediaGallery.isValidIdentifier
local isYouTubeVideo = MediaGallery.isYouTubeVideo
local openYouTubeVideoWithAgeCheck = MediaGallery.openYouTubeVideoWithAgeCheck
local useFilteredMediaItems = MediaGallery.useFilteredMediaItems
local useMediaGalleryVideoAnalytics = MediaGallery.useMediaGalleryVideoAnalytics

local useMediaGalleryFullscreen = require(script.Parent.useMediaGalleryFullscreen)

local FFlagLuaAppEdpMomentVideo = require(parent.SharedFlags).FFlagLuaAppEdpMomentVideo

local function SduiMediaGallery(props)
	local eventIngest = props.sduiContext.dependencies.eventIngest
	local appPage = props.sduiContext.appPage
	local universeId = props.universeId or ""
	local placeId = props.placeId
	local mediaGalleryAnalyticsContext = props.mediaGalleryAnalyticsContext or "ExperienceDetailsPage"

	local videoPlaybackCoordinator = React.useMemo(function()
		return VideoPlaybackCoordinator.new()
	end, {})

	local result
	if FFlagLuaAppEdpMomentVideo then
		result = React.useMemo(function()
			local result = table.create(#props.items)
			for k, item in props.items do
				local attributionComponentConfig = item.attributionComponentConfig
				if attributionComponentConfig == nil then
					result[k] = item
				else
					local clone = table.clone(item)
					clone.attributionComponent = React.createElement(
						getSduiComponentWrapper(attributionComponentConfig),
						{
							componentConfig = attributionComponentConfig,
							sduiContext = props.sduiContext,
							debugName = "SduiMediaGallery.AttributionComponent",
						}
					)
					result[k] = clone
				end
			end
			return result
		end, { props.items, props.sduiContext })
	end

	local filteredItems = useFilteredMediaItems(
		if FFlagLuaAppEdpMomentVideo then result else props.items,
		universeId,
		appPage
	)

	local videoAnalytics = useMediaGalleryVideoAnalytics(universeId, placeId or "", filteredItems)

	local dispatch = props.sduiContext.dependencies.dispatch

	local onYouTubeVideoPlay = React.useCallback(function(p)
		openYouTubeVideoWithAgeCheck(p.videoHash, p.videoTitle, dispatch, function()
			openYouTubeVideoEvent(
				eventIngest,
				"gameDetailsAccordianImage",
				p.videoTitle,
				p.videoHash,
				universeId,
				"play"
			)
		end)
	end, { eventIngest, universeId, dispatch })

	local onMediaChanged = React.useCallback(function(key: number, flag: boolean?)
		local filteredItem = filteredItems[key]
		if not filteredItem then
			return
		end
		sendMediaGalleryMediaChanged(
			eventIngest,
			mediaGalleryAnalyticsContext,
			filteredItem,
			universeId,
			flag,
			isYouTubeVideo(filteredItem.assetTypeId),
			placeId
		)
	end, { filteredItems, eventIngest, universeId, placeId, mediaGalleryAnalyticsContext })

	local onFullscreenMediaChanged = React.useCallback(function(key: number, flag: boolean?)
		local filteredItem = filteredItems[key]
		if not filteredItem then
			return
		end
		sendMediaGalleryMediaChanged(
			eventIngest,
			"MediaGallerySnappingFull",
			filteredItem,
			universeId,
			flag,
			nil,
			placeId
		)
	end, { filteredItems, eventIngest, universeId, placeId })

	local mediaGalleryFullscreen = useMediaGalleryFullscreen({
		fullscreenEnabled = props.fullscreenEnabled,
		filteredItems = filteredItems,
		universeId = universeId,
		placeId = placeId,
		mediaGalleryAnalyticsContext = mediaGalleryAnalyticsContext,
		eventIngest = eventIngest,
		onYouTubeVideoPlay = onYouTubeVideoPlay,
		onFullscreenMediaChanged = onFullscreenMediaChanged,
		videoPlaybackCoordinator = videoPlaybackCoordinator,
		videoAnalytics = videoAnalytics,
		cornerRadius = props.cornerRadius,
		overlay = props.overlay,
	})

	local items = React.useMemo(function()
		if #filteredItems > 0 then
			return filteredItems
		end
		local imageId = props.fallbackImageId
		if not imageId and isValidIdentifier(placeId) then
			imageId = `rbxthumb://type=GameThumbnail&id={placeId}&w=768&h=432`
		end
		if imageId then
			return { { imageId = imageId } }
		end
		return filteredItems
	end, { filteredItems, props.fallbackImageId, placeId })

	React.useEffect(function()
		for _, filteredItem in filteredItems do
			if isYouTubeVideo(filteredItem.assetTypeId) and filteredItem.videoHash then
				openYouTubeVideoEvent(
					eventIngest,
					"gameDetailsAccordianImage",
					filteredItem.videoTitle,
					filteredItem.videoHash,
					universeId,
					"view"
				)
				return
			end
		end
	end, { eventIngest, filteredItems, universeId })

	local flag = #items == 0

	local ref = React.useRef(false)
	local onMediaResolved = React.useCallback(function(mediaFound: boolean)
		if not ref.current and props.onFirstMediaResolved then
			ref.current = true
			props.onFirstMediaResolved(nil, nil, { metadata = { mediaFound = mediaFound } })
		end
	end, { props.onFirstMediaResolved })

	React.useEffect(function()
		if flag and not ref.current and props.onFirstMediaResolved then
			onMediaResolved(false)
		end
	end, { flag, onMediaResolved, props.onFirstMediaResolved })

	if flag then
		return nil
	end

	return React.createElement("Frame", {
		AnchorPoint = props.anchorPoint,
		Position = props.position,
		LayoutOrder = props.layoutOrder,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
	}, {
		MediaGallery = React.createElement(MediaGalleryCarousel, {
			items = items,
			startIndex = mediaGalleryFullscreen.previewStartIndex,
			analyticsSourceId = universeId,
			itemPadding = props.itemPadding,
			aspectRatio = props.aspectRatio,
			autoAdvanceEnabled = props.autoAdvanceEnabled ~= false and not mediaGalleryFullscreen.isFullscreen,
			autoAdvanceIntervalSeconds = props.autoAdvanceIntervalSeconds,
			showPageIndicators = props.showPageIndicators,
			isMediaGalleryOccluded = mediaGalleryFullscreen.isFullscreen,
			autoplay = props.autoplay,
			muted = props.muted,
			looped = props.looped,
			showPlayButton = props.showPlayButton,
			showProgressBar = props.showProgressBar,
			showGradient = props.showGradient,
			gradientOverlayHeight = props.gradientOverlayHeight,
			onYouTubeVideoPlay = onYouTubeVideoPlay,
			onFullscreenToggle = mediaGalleryFullscreen.onFullscreenToggle,
			onMediaChanged = onMediaChanged,
			onMediaResolved = onMediaResolved,
			videoPlaybackCoordinator = videoPlaybackCoordinator,
			videoAnalytics = videoAnalytics,
			cornerRadius = props.cornerRadius,
			fullscreenEnabled = props.fullscreenEnabled,
			overlay = props.overlay,
			Size = UDim2.fromScale(1, 0),
			AnchorPoint = props.anchorPoint,
			Position = props.position,
		}),
	})
end

return React.memo(SduiMediaGallery)