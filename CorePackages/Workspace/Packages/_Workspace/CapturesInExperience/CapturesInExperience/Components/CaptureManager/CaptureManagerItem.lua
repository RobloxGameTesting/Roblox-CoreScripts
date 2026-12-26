local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local CapturesCommon = require(parent.CapturesCommon)
local Cryo = require(parent.Cryo)
local Foundation = require(parent.Foundation)
local Checkbox = Foundation.Checkbox

local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local UIBlox = require(parent.UIBlox)

local Images = UIBlox.App.ImageSet.Images
local Text = Foundation.Text

local useAnalytics = require(Package.Analytics.useAnalytics)
local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local useSelector = RoactUtils.Hooks.RoactRodux.useSelector

local CaptureType = require(Package.Enums.CaptureType)
local Constants = require(Package.Constants)
local EventNames = require(Package.Analytics.EventNames)
local getContentFromObject = CapturesCommon.Utils.getContentFromObject
local getCropSize = CapturesCommon.Utils.getCropSize
local getFormatTime = require(Package.Utils.getFormatTime)
local SelectCapture = require(Package.Thunks.SelectCapture)
local Types = require(Package.Types)

local FFlagUseRbxstorageInGallery = require(Package.Flags.FFlagUseRbxstorageInGallery)

local FFlagEnableCapturesGalleryRetrievalCoreScript = require(Package.Flags.FFlagEnableCapturesGalleryRetrievalCoreScript)

local function CaptureManagerItem(p)
	local analytics = useAnalytics()
	local dispatch = useDispatch()
	local state, setState = React.useState(Vector2.new(0, 0))
	local state2, setState2 = React.useState(Vector2.new(0, 0))
	local size, setSize = React.useState(UDim2.fromScale(1, 1))
	local state3, setState3 = React.useState(false)

	local result = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].CaptureManager.SelectedCaptures
	end)

	local onActivated = React.useCallback(function()
		setState3(not state3)
		analytics.fireEvent(EventNames.CapturesManagerItemActivated)
		dispatch(SelectCapture(p.capture))
	end, { state3, p.capture })

	local callback = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize)
	end, {})

	local callback2 = React.useCallback(function(p)
		local resolution = p.Resolution
		setState2(resolution)
	end, {})

	React.useEffect(function()
		setSize(getCropSize(state, state2))
	end, { state, state2 })

	React.useEffect(function()
		setState3(Cryo.List.find(result, p.capture) ~= nil)
	end, { result, p.capture })

	return React.createElement("ImageButton", {
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Image = if FFlagEnableCapturesGalleryRetrievalCoreScript then nil
			elseif p.capture.type == CaptureType.Screenshot
			then p.capture.contentId
			elseif FFlagUseRbxstorageInGallery then p.capture.thumbnailKey
			else nil,

		ImageContent = if FFlagEnableCapturesGalleryRetrievalCoreScript then getContentFromObject(p.capture) else nil,

		ImageTransparency = if state3 then 0.5 else 0,
		ScaleType = Enum.ScaleType.Crop,
		Size = UDim2.fromScale(1, 1),
		[React.Change.AbsoluteSize] = if not FFlagUseRbxstorageInGallery then callback else nil,
		[React.Event.Activated] = onActivated,
	}, {
		CheckboxFrame = React.createElement("Frame", {
			BackgroundTransparency = 1,
			Position = UDim2.new(1, -34, 0, 8),
			Size = UDim2.fromOffset(26, 26),
			ZIndex = 2,
		}, {
			Checkbox = if state3
				then React.createElement(Checkbox, {
					isChecked = true,
					isDisabled = false,
					LayoutOrder = 1,
					label = "",
					onActivated = onActivated,
				})
				else React.createElement("ImageButton", {
					BackgroundTransparency = 1,
					Image = Images["squircles/hollow"].Image,
					ImageRectOffset = Images["squircles/hollow"].ImageRectOffset,
					ImageRectSize = Images["squircles/hollow"].ImageRectSize,
					ImageTransparency = 0.7,
					Size = UDim2.fromOffset(26, 26),
					[React.Event.Activated] = onActivated,
				}),
		}),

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
				[React.Event.Loaded] = callback2,
			})
			else nil,
	})
end

return CaptureManagerItem