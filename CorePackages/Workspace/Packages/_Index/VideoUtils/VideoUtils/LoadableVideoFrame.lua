local ContentProvider = game:GetService("ContentProvider")

local VideoUtils = script:FindFirstAncestor("VideoUtils")
local parent = VideoUtils.Parent

local EditedVideoFrame = require(VideoUtils.EditedVideoFrame)
local VideoFrameWrapper = require(VideoUtils.VideoFrameWrapper)
local getAuthorizedVideoUri = require(VideoUtils.getAuthorizedVideoUri)

local ArgCheck = require(parent.ArgCheck)
local loadableImage = require(parent.UIBlox).App.Loading.LoadableImage
local React = require(parent.React)

local Foundation = require(parent.Foundation)
local Radius = Foundation.Enums.Radius
local Skeleton = Foundation.Skeleton

local getVideoEdits = require(script.Parent.getVideoEdits)

local FFlagLuaAppEdpMediaGalleryAutoAdvance = require(parent.SharedFlags).FFlagLuaAppEdpMediaGalleryAutoAdvance
local FFlagLuaAppEdpMediaGalleryFullScreen = require(parent.SharedFlags).FFlagLuaAppEdpMediaGalleryFullScreen
local FFlagLuaAppEdpConsoleMediaGalleryVideo = require(parent.SharedFlags).FFlagLuaAppEdpConsoleMediaGalleryVideo
local FFlagLuaAppEnableNxMRoduxApportioning = require(parent.SharedFlags).FFlagLuaAppEnableNxMRoduxApportioning

local FFlagLuaAppHomePageFirstImageLoadObserver = require(parent.SharedFlags).FFlagLuaAppHomePageFirstImageLoadObserver
local FFlagLuaAppHomeMomentVideoFallback = require(parent.SharedFlags).FFlagLuaAppHomeMomentVideoFallback
local FFlagLuaAppVideoLoadFailureFallback = require(parent.SharedFlags).FFlagLuaAppVideoLoadFailureFallback
local FFlagLuaAppVideoPlayerTrimAndMusic = require(parent.SharedFlags).FFlagLuaAppVideoPlayerTrimAndMusic
local FFlagPromptsVideoSheetSupport = require(parent.SharedFlags).FFlagPromptsVideoSheetSupport

local function LoadableVideoFrame(props, p)
	local state, setState = React.useState(false)

	local state2, setState2
	local ref
	local ref2
	if FFlagLuaAppVideoLoadFailureFallback then
		state2, setState2 = React.useState(false)
		ref = React.useRef(nil)

		ref2 = React.useRef(props.onVideoLoadFailed)
		ref2.current = props.onVideoLoadFailed
	end

	local ref3 = if FFlagLuaAppEdpMediaGalleryAutoAdvance or FFlagLuaAppEdpMediaGalleryFullScreen or FFlagLuaAppEdpConsoleMediaGalleryVideo or FFlagLuaAppEnableNxMRoduxApportioning
		then nil
		else React.useRef(nil)
	local ref4 = React.useRef(nil)

	if props.shouldStartPlayback and ref4.current == nil then
		ref4.current = tick()
	elseif not props.shouldStartPlayback then
		ref4.current = nil
	end

	local flag = props.thumbnail ~= nil and props.thumbnail ~= ""

	local v
	if FFlagLuaAppVideoLoadFailureFallback then
		if FFlagLuaAppHomeMomentVideoFallback then
			v = getAuthorizedVideoUri(props.video, props.accessContext)
		else
			v = props.video
		end

		React.useEffect(function()
			setState2(false)

			if not props.shouldStartPlayback or v == "" then
				return nil
			end

			local current = { finished = false, failed = false, connection = nil }
			ref.current = current
			local function onFetchStatus(assetFetchStatus)
				if
					current.finished
					or assetFetchStatus ~= Enum.AssetFetchStatus.Failure
						and assetFetchStatus ~= Enum.AssetFetchStatus.TimedOut
				then
					return
				end
				current.finished = true
				current.failed = true
				if current.connection then
					current.connection:Disconnect()
				end
				setState2(true)
				if ref2.current then
					ref2.current(assetFetchStatus.Name)
				end
			end

			current.connection = ContentProvider:GetAssetFetchStatusChangedSignal(v):Connect(onFetchStatus)
			onFetchStatus(ContentProvider:GetAssetFetchStatus(v))

			return function()
				current.finished = true
				ref.current = nil
				if current.connection then
					current.connection:Disconnect()
				end
			end
		end, { v, props.shouldStartPlayback, ref, ref2 })
	end

	local onLoaded = React.useCallback(
		function()
			if FFlagLuaAppVideoLoadFailureFallback and ref.current then
				local current = ref.current
				if current.failed then
					return
				end
				current.finished = true
				if current.connection then
					current.connection:Disconnect()
				end
			end

			local current

			if
				FFlagLuaAppEdpMediaGalleryAutoAdvance
				or FFlagLuaAppEdpMediaGalleryFullScreen
				or FFlagLuaAppEdpConsoleMediaGalleryVideo
				or FFlagLuaAppEnableNxMRoduxApportioning
			then
				if typeof(p) == "table" then
					current = p.current
				else
					warn(`unsupported ref type: {typeof(p)}`)
				end
			else
				current = ref3.current
			end

			if current ~= nil then
				local now = tick()
				ArgCheck.assert(ref4.current and now >= ref4.current)

				local elapsed
				if ref4.current and now >= ref4.current then
					elapsed = now - ref4.current
				else
					elapsed = -1
				end

				if props.onVideoLoaded then
					local v

					if FFlagLuaAppVideoPlayerTrimAndMusic and props.edits and props.edits.trim then
						local playbackRange, v2 = getVideoEdits.getPlaybackRange(current.TimeLength, props.edits.trim)
						v = v2 - playbackRange
					else
						v = current.TimeLength
					end

					props.onVideoLoaded(
						if FFlagLuaAppVideoPlayerTrimAndMusic then v else current.TimeLength,
						elapsed
					)
				end

				setState(true)
			end
		end,
		{
			props.onVideoLoaded,
			if FFlagLuaAppVideoPlayerTrimAndMusic and props.edits and props.edits.trim
				then props.edits.trim.startTime
				else nil,

			if FFlagLuaAppVideoPlayerTrimAndMusic and props.edits and props.edits.trim
				then props.edits.trim.endTime
				else nil,

			if FFlagLuaAppEdpMediaGalleryAutoAdvance or FFlagLuaAppEdpMediaGalleryFullScreen or FFlagLuaAppEdpConsoleMediaGalleryVideo or FFlagLuaAppEnableNxMRoduxApportioning
				then p
				else ref3,

			ref4,
			if FFlagLuaAppVideoLoadFailureFallback then ref else nil,
		}
	)

	local v2 = if FFlagLuaAppEdpMediaGalleryAutoAdvance or FFlagPromptsVideoSheetSupport
		then React.useCallback(function()
			if FFlagLuaAppEdpMediaGalleryAutoAdvance and props.onVideoEnded then
				props.onVideoEnded()
			end
			if FFlagPromptsVideoSheetSupport and props.onExclusiveVideoEnded then
				props.onExclusiveVideoEnded()
			end
		end, { props.onVideoEnded, props.onExclusiveVideoEnded })
		else nil

	local onLooped = React.useCallback(function()
		if props.onVideoLooped then
			props.onVideoLooped()
		end
	end, { props.onVideoLooped })

	return React.createElement("Frame", {
		[React.Tag] = FFlagLuaAppHomePageFirstImageLoadObserver and "observed-image" or nil,
		Size = UDim2.fromScale(1, 1),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ClipsDescendants = true,
	}, {
		VideoFrame = React.createElement(
			if FFlagLuaAppVideoPlayerTrimAndMusic and props.edits then EditedVideoFrame else VideoFrameWrapper,
			{
				videoFrameRef = if FFlagLuaAppEdpMediaGalleryAutoAdvance or FFlagLuaAppEdpMediaGalleryFullScreen or FFlagLuaAppEdpConsoleMediaGalleryVideo or FFlagLuaAppEnableNxMRoduxApportioning
					then p
					else ref3,

				video = if FFlagLuaAppVideoLoadFailureFallback then v
					elseif FFlagLuaAppHomeMomentVideoFallback then getAuthorizedVideoUri(
						props.video,
						props.accessContext
					)
					else props.video,
				isPlaying = props.shouldStartPlayback and (not FFlagLuaAppVideoLoadFailureFallback or not state2),
				looped = props.looped,
				edits = if FFlagLuaAppVideoPlayerTrimAndMusic then props.edits else nil,
				volume = if props.muted then 0 else nil,
				onLoaded = onLoaded,
				onLooped = onLooped,
				onEnded = if FFlagLuaAppEdpMediaGalleryAutoAdvance or FFlagPromptsVideoSheetSupport then v2 else nil,

				cornerRadius = props.cornerRadius,
				zIndex = 4,
			}
		),

		VideoThumbnail = if props.thumbnailComponentOverride
			then React.createElement("Frame", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 2,
			}, { Thumbnail = props.thumbnailComponentOverride })
			elseif flag then React.createElement(loadableImage, {
				BackgroundTransparency = 1,
				Image = props.thumbnail,
				Size = UDim2.new(1, 0, 1, if props.ScaleType == Enum.ScaleType.Tile then props.cornerRadius else 0),
				cornerRadius = UDim.new(0, props.cornerRadius),
				showFailedStateWhenLoadingFailed = true,
				useShimmerAnimationWhileLoading = true,
				ZIndex = 2,
				ScaleType = props.ScaleType,
				TileSize = if props.ScaleType == Enum.ScaleType.Tile and props.cornerRadius
					then UDim2.new(1, 0, 1, -props.cornerRadius)
					else nil,
			})
			else nil,

		Skeleton = if props.shouldStartPlayback and not state and (not FFlagLuaAppVideoLoadFailureFallback or not state2)
			then React.createElement(Skeleton, {
				Size = UDim2.fromScale(1, 1),
				radius = if props.cornerRadius then Radius.Medium else nil,
				ZIndex = 3,
			})
			else nil,
	})
end

if
	FFlagLuaAppEdpMediaGalleryAutoAdvance
	or FFlagLuaAppEdpMediaGalleryFullScreen
	or FFlagLuaAppEdpConsoleMediaGalleryVideo
	or FFlagLuaAppEnableNxMRoduxApportioning
then
	return React.forwardRef(LoadableVideoFrame)
end

return LoadableVideoFrame