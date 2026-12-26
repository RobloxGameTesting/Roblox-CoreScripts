local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local AppCommonLib = require(parent.AppCommonLib)
local CapturesCommon = require(parent.CapturesCommon)
local React = require(parent.React)
local RobloxAppHooks = require(parent.RobloxAppHooks)
local UIBlox = require(parent.UIBlox)
local UserGameSettings = UserSettings():GetService("UserGameSettings")

local memoize = AppCommonLib.memoize

local useScreenSize = RobloxAppHooks.useScreenSize
local useStyle = UIBlox.Core.Style.useStyle

local CaptureType = require(Package.Enums.CaptureType)
local getContentFromObject = CapturesCommon.Utils.getContentFromObject
local getCaptureSize = require(Package.Utils.getCaptureSize)
local MediaPlayer = CapturesCommon.Components.MediaPlayer
local Types = require(Package.Types)

local FFlagUseMediaPlayerInCarousel = require(parent.SharedFlags).FFlagUseMediaPlayerInCarousel
local FFlagUseRbxstorageInGallery = require(Package.Flags.FFlagUseRbxstorageInGallery)
local FFlagCapturesCarouselMomentsButton = require(Package.Flags.FFlagCapturesCarouselMomentsButton)

local FFlagEnableCapturesGalleryRetrievalCoreScript = require(Package.Flags.FFlagEnableCapturesGalleryRetrievalCoreScript)

local memoize2 = memoize(function(vector: Vector2, vector_2: Vector2): Vector2
	local ratio = vector.X / vector.Y

	local x = vector_2.X
	local y = math.floor(x / ratio)

	if y > vector_2.Y then
		y = vector_2.Y
		x = math.floor(y * ratio)
	end

	return Vector2.new(x, y)
end)

local function getDeleteTransitionSize(value: number): UDim2 -- 1 equivalent call inferred from this helper
	return UDim2.fromScale(value, value)
end

local function getDeleteTransitionTransparency(p)
	return if UserGameSettings.ReducedMotion then p else 1
end

local function getCapturesItemSize(p)
	if UserGameSettings.ReducedMotion then return UDim2.fromScale(1, 1) end
	return (getDeleteTransitionSize(p)) -- inferred equivalent call
end
local function getFullScreenSize(state, screenSize): UDim2 -- 1 equivalent call inferred from this helper
	local ratio = state.X / state.Y

	local yOffset = screenSize.X / ratio
	if yOffset <= screenSize.Y then
		return UDim2.fromOffset(screenSize.X, yOffset)
	end
	local xOffset = screenSize.Y * ratio
	return UDim2.fromOffset(xOffset, screenSize.Y)
end

local function CarouselItem(props)
	local style = useStyle()

	local itemSize = props.itemSize
	local state, setState = React.useBinding(0)
	local state2, setState2 = React.useState(Vector2.new(0, 0))
	local screenSize = useScreenSize()
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local state3, setState3 = React.useState(false)

	local imagePadding = props.imagePadding
	local itemIndex = props.itemIndex

	local callback = React.useCallback(function(guiObject)
		setState(guiObject.AbsolutePosition.X)
	end, { setState })

	React.useEffect(function()
		return function()
			if ref2.current then
				ref2.current.Video = ""
			end
		end
	end, {})

	React.useEffect(function()
		if FFlagEnableCapturesGalleryRetrievalCoreScript then
			if props.capture.CaptureType == Enum.CaptureType.Screenshot then
				setState2(itemSize)
			end
			return
		end

		if props.capture.type == CaptureType.Video then
			return
		end

		task.spawn(function()
			local captureSize = getCaptureSize(props.capture.contentId)
			if captureSize then
				setState2(captureSize)
			else
				setState2(itemSize)
			end
		end)
	end, { itemSize, props.capture })

	local onLoaded = React.useCallback(function(current)
		ref2.current = current
		local resolution = current.Resolution
		setState2(Vector2.new(resolution.X, resolution.Y))
	end, {})

	local callback2 = React.useCallback(function(x: number): (number, number)
		local halfX = itemSize.X / 2
		local halfX2 = screenSize.X / 2
		local sum = x + halfX

		local difference = math.abs(halfX2 - sum)
		local v = if difference < 25 then 0 else difference - 25

		local sign = math.sign(halfX2 - sum)
		local clamped = math.min(1, v / (itemSize.X - 25))

		return sign, clamped
	end, { itemSize, itemIndex, screenSize })

	local callback3 = React.useCallback(function(p: number): UDim2
		local _, v = callback2(p)
		local vector = memoize2(state2, itemSize)
		if v == 0 then
			return UDim2.fromOffset(vector.X, vector.Y)
		end

		local remaining = 1 - props.unfocusedSizeMultiplier
		local remaining2 = 1 - v * remaining

		local yOffset = vector.Y * remaining2
		local xOffset = vector.X * remaining2

		yOffset = math.floor(yOffset)
		xOffset = math.floor(xOffset)

		return UDim2.fromOffset(xOffset, yOffset)
	end, { state2, itemSize, props.unfocusedSizeMultiplier, callback2 })

	local callback4 = React.useCallback(function(p: number): UDim2
		local v, v2 = callback2(p)
		if v2 == 0 then
			return UDim2.fromScale(0.5, 0.5)
		end

		local result = callback3(p)

		local offset = result.X.Offset
		local x = itemSize.X

		local v3 = x / 2 - imagePadding - offset / 2
		v3 *= v2

		return UDim2.new(0.5, v3 * v, 0.5, 0)
	end, { state2, imagePadding, itemSize, screenSize, callback2, callback3 })

	local transparency = style.Theme.Overlay.Transparency

	local callback5 = React.useCallback(function(p: number)
		local _, v = callback2(p)
		return 1 - (1 - transparency) * v
	end, { transparency, callback2 })

	local callback6 = React.useCallback(function(p)
		local absoluteXPosition = p.absoluteXPosition
		local fadeOutBinding = p.fadeOutBinding

		if UserGameSettings.ReducedMotion and fadeOutBinding then
			return 1
		elseif fadeOutBinding then
			local result = callback5(absoluteXPosition)
			return math.min(result, fadeOutBinding)
		end
		return callback5(absoluteXPosition)
	end, { callback5 })

	local onExpandCallback = React.useCallback(function()
		if props.onExpandCallback then
			props.onExpandCallback(props.itemIndex)
		end
		setState3(not state3)
	end, { state3, props.onExpandCallback, props.itemIndex })

	local onMuteCallback = React.useCallback(function()
		if props.onMuteCallback then
			props.onMuteCallback()
		end
	end, { props.onMuteCallback })

	local renderOnFailed = React.useCallback(function()
		return (React.createElement("Frame", { Size = UDim2.fromScale(1, 1) }))
	end, {})

	local isScreenshot
	if FFlagEnableCapturesGalleryRetrievalCoreScript then
		isScreenshot = props.capture.CaptureType == Enum.CaptureType.Screenshot
	else
		isScreenshot = props.capture.type == CaptureType.Screenshot
	end

	local isVideo
	if FFlagEnableCapturesGalleryRetrievalCoreScript then
		isVideo = props.capture.CaptureType == Enum.CaptureType.Video
	else
		isVideo = props.capture.type == CaptureType.Video
	end
	local isPlaybackPaused = FFlagCapturesCarouselMomentsButton and props.isPlaybackPaused == true

	local result
	if FFlagCapturesCarouselMomentsButton and FFlagUseMediaPlayerInCarousel then
		local isHeld, setIsHeld = React.useBinding(false)

		local ref3 = React.useRef(false)

		result = React.useMemo(function()
			return React.joinBindings({
				isHeld = isHeld,
				xPos = state,
			}):map(function(value): boolean
				if value.isHeld then
					return false
				end

				local _, v = callback2(value.xPos)
				return v < 0.5
			end)
		end, { state, callback2, isHeld })

		React.useEffect(function()
			if isPlaybackPaused then
				local current = ref.current
				ref3.current = current ~= nil and current.Playing
				setIsHeld(true)
			elseif ref3.current or not props.isSelected then
				ref3.current = false
				setIsHeld(false)
			end
		end, { isPlaybackPaused, props.isSelected })

		React.useEffect(function()
			local current = ref.current
			if isPlaybackPaused or current == nil then
				return
			end

			local playingChangedConnection = current:GetPropertyChangedSignal("Playing"):Connect(function()
				if current.Playing then
					setIsHeld(false)
				end
			end)

			return function()
				playingChangedConnection:Disconnect()
			end
		end, { isPlaybackPaused })
	end

	local v
	if FFlagEnableCapturesGalleryRetrievalCoreScript then
		v = getContentFromObject(props.capture)
	else
		v = props.capture.contentId
	end

	local capture
	if FFlagEnableCapturesGalleryRetrievalCoreScript then
		capture = props.capture
	else
		capture = props.capture.videoCapture
	end

	return React.createElement("Frame", {
		AnchorPoint = Vector2.new(0.5, 0.5),
		BackgroundTransparency = 1,
		Position = UDim2.fromScale(0.5, 0.5),
		Size = UDim2.fromScale(1, 1),
		[React.Change.AbsolutePosition] = callback,
	}, {
		FullScreenOffset = React.createElement("UIPadding", {
			PaddingTop = UDim.new(0, if state3 then 16 else 0),
		}),

		CaptureContainer = React.createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Position = if state3 then UDim2.fromScale(0.5, 0.5) else state:map(callback4),
			Size = if state3 then getFullScreenSize(state2, screenSize) else state:map(callback3), -- inferred equivalent call
		}, {
			CaptureImage = if isScreenshot
				then React.createElement("ImageLabel", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = style.Theme.BackgroundContrast.Color,
					BackgroundTransparency = if FFlagEnableCapturesGalleryRetrievalCoreScript then 0 else 1,
					BorderSizePixel = 0,
					Image = if FFlagEnableCapturesGalleryRetrievalCoreScript then nil else v,
					ImageContent = if FFlagEnableCapturesGalleryRetrievalCoreScript then v else nil,
					Position = UDim2.fromScale(0.5, 0.5),
					ScaleType = if FFlagEnableCapturesGalleryRetrievalCoreScript
						then Enum.ScaleType.Fit
						else Enum.ScaleType.Crop,
					Size = if props.fadeOutBinding
						then props.fadeOutBinding:map(getCapturesItemSize)
						else UDim2.fromScale(1, 1),
					Visible = state2 ~= Vector2.new(0, 0),
					ZIndex = 1,
				})
				else nil,

			CaptureVideo = if isVideo
				then (if FFlagUseMediaPlayerInCarousel then React.createElement(MediaPlayer, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = style.Theme.BackgroundContrast.Color,
					BackgroundTransparency = if FFlagEnableCapturesGalleryRetrievalCoreScript then 0 else 1,
					BorderSizePixel = 0,
					isOverlayDisabled = not props.isSelected or props.isDisabled,
					isTimeHidden = screenSize.X > screenSize.Y and state2.Y > state2.X and not state3,
					Looped = true,
					onExpandCallback = onExpandCallback,
					onMuteCallback = onMuteCallback,
					onLoaded = onLoaded,
					Playing = props.isSelected and (result or state:map(function(value): boolean
						local _, v = callback2(value)
						return v < 0.5
					end)),
					Position = UDim2.fromScale(0.5, 0.5),
					renderOnFailed = renderOnFailed,
					Size = if props.fadeOutBinding
						then props.fadeOutBinding:map(getCapturesItemSize)
						else UDim2.fromScale(1, 1),
					VideoContent = getContentFromObject(capture),
					videoRef = ref,
					ZIndex = if state3 then 5 else 1,
				}) else React.createElement("VideoFrame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundTransparency = 1,
					Playing = (not FFlagCapturesCarouselMomentsButton or not isPlaybackPaused)
						and state:map(function(value): boolean
							local _, v = callback2(value)
							return v < 0.5
						end),
					Position = UDim2.fromScale(0.5, 0.5),
					Looped = true,
					Size = if props.fadeOutBinding
						then props.fadeOutBinding:map(getCapturesItemSize)
						else UDim2.fromScale(1, 1),
					Video = if not FFlagUseRbxstorageInGallery then props.capture.contentId else nil,

					VideoContent =
						if FFlagUseRbxstorageInGallery then getContentFromObject(props.capture.videoCapture) else nil,

					Volume = 0,
					ZIndex = 1,
					[React.Event.Loaded] = onLoaded,
				}))
				else nil,

			Overlay = React.createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = style.Theme.Overlay.Color,
				BackgroundTransparency = React.joinBindings({
					absoluteXPosition = state,
					fadeOutBinding = props.fadeOutBinding,
				}):map(callback6),
				BorderSizePixel = 0,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = if props.fadeOutBinding
					then props.fadeOutBinding:map(getCapturesItemSize)
					else UDim2.fromScale(1, 1),
				ZIndex = 2,
			}),

			TransitionOverlay = React.createElement("Frame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundColor3 = style.Theme.BackgroundContrast.Color,
				BackgroundTransparency =
					if props.transitionBinding then props.transitionBinding:map(getDeleteTransitionTransparency) else 1,
				BorderSizePixel = 0,

				Position = UDim2.fromScale(0.5, 0.5),
				Size = UDim2.fromScale(1, 1),
				ZIndex = 3,
			}),

			FullScreenBackground = if FFlagUseMediaPlayerInCarousel and state3
				then React.createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 0.5),
					BackgroundColor3 = style.Theme.BackgroundContrast.Color,
					BackgroundTransparency = 0,
					BorderSizePixel = 0,
					Position = UDim2.fromScale(0.5, 0.5),
					Size = UDim2.fromOffset(screenSize.X, screenSize.Y),
					ZIndex = 4,
				})
				else nil,
		}),
	})
end

return CarouselItem