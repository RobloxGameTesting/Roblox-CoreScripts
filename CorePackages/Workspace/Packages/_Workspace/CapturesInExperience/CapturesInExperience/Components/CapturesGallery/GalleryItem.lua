local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local CapturesCommon = require(parent.CapturesCommon)
local Foundation = require(parent.Foundation)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)

local useAnalytics = require(Package.Analytics.useAnalytics)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local CaptureType = require(Package.Enums.CaptureType)
local CarouselOpened = require(Package.Actions.CarouselOpened)
local EventNames = require(Package.Analytics.EventNames)
local getContentFromObject = CapturesCommon.Utils.getContentFromObject
local getCropSize = CapturesCommon.Utils.getCropSize
local getFormatTime = require(Package.Utils.getFormatTime)
local Types = require(Package.Types)

local Text = Foundation.Text

local FFlagUseRbxstorageInGallery = require(Package.Flags.FFlagUseRbxstorageInGallery)

local FFlagEnableCapturesGalleryRetrievalCoreScript = require(Package.Flags.FFlagEnableCapturesGalleryRetrievalCoreScript)

local function GalleryItem(p)
	local analytics = useAnalytics()
	local dispatch = useDispatch()

	local state, setState = React.useState(Vector2.new(0, 0))
	local state2, setState2 = React.useState(Vector2.new(0, 0))
	local size, setSize = React.useState(UDim2.fromScale(1, 1))

	local callback = React.useCallback(function()
		analytics.fireEvent(EventNames.CapturesCarouselOpened)
		dispatch(CarouselOpened(p.captureIndex))
	end, {})

	local callback2 = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize)
	end, {})

	local callback3 = React.useCallback(function(p)
		local resolution = p.Resolution
		setState2(resolution)
	end, {})

	React.useEffect(function()
		setSize(getCropSize(state, state2))
	end, { state, state2 })

	return React.createElement("ImageButton", {
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Image = if FFlagEnableCapturesGalleryRetrievalCoreScript then nil
			elseif p.capture.type == CaptureType.Screenshot
			then p.capture.contentId
			elseif p.capture.type == CaptureType.Video
			then p.capture.thumbnailKey
			else nil,

		ImageContent = if FFlagEnableCapturesGalleryRetrievalCoreScript then getContentFromObject(p.capture) else nil,

		ScaleType = Enum.ScaleType.Crop,
		Size = UDim2.fromScale(1, 1),
		[React.Change.AbsoluteSize] = if not FFlagUseRbxstorageInGallery then callback2 else nil,
		[React.Event.Activated] = callback,
	}, {
		TimeLength = if FFlagEnableCapturesGalleryRetrievalCoreScript and p.capture.CaptureType == Enum.CaptureType.Video
			then React.createElement(Text, {
				LayoutOrder = 2,
				Text = getFormatTime(p.capture.TimeLength),
				tag = "text-title-large content-emphasis auto-xy size-full text-align-x-right text-align-y-bottom padding-x-small padding-y-xsmall",
			})
			elseif FFlagEnableCapturesGalleryRetrievalCoreScript and p.capture.CaptureType == Enum.CaptureType.Screenshot
			then nil
			elseif FFlagUseRbxstorageInGallery and p.capture.type == CaptureType.Video
			then React.createElement(Text, {
				LayoutOrder = 2,
				Text = getFormatTime(p.capture.videoCapture.TimeLength),
				tag = "text-title-large content-emphasis auto-xy size-full text-align-x-right text-align-y-bottom padding-x-small padding-y-xsmall",
			})
			else nil,

		VideoPreview = if not FFlagUseRbxstorageInGallery and p.capture.type == CaptureType.Video
			then React.createElement("VideoFrame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Playing = false,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = size,
				Video = p.capture.contentId,
				[React.Event.Loaded] = callback3,
			})
			else nil,
	})
end

return GalleryItem