local Package = script.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)

local CaptureType = require(Package.Enums.CaptureType)
local MediaPlayer = require(Package.Components.MediaPlayer)
local Types = require(Package.Types)
local getCropSize = require(Package.Utils.getCropSize)
local getFitSize = require(Package.Utils.getFitSize)

local FFlagUseRbxStorageInCapturesCommon = require(Package.Flags.FFlagUseRbxStorageInCapturesCommon)

local function CaptureItem(props)
	local state, setState = React.useState(Vector2.new(0, 0))
	local state2, setState2 = React.useState(Vector2.new(0, 0))
	local size, setSize = React.useState(UDim2.fromScale(1, 1))

	local callback = React.useCallback(function(p)
		local resolution = p.Resolution
		setState2(resolution)
	end, {})

	local callback2 = React.useCallback(function(guiObject)
		setState(guiObject.AbsoluteSize)
	end, {})

	React.useEffect(function()
		if props.scaleType == Enum.ScaleType.Fit then
			setSize(getFitSize(state, state2))
		else
			setSize(getCropSize(state, state2))
		end
	end, { state, state2 })

	return React.createElement("ImageButton", {
		BackgroundTransparency = 1,
		ClipsDescendants = true,
		Image = if props.capture.type == CaptureType.Screenshot
			then props.capture.contentId
			elseif FFlagUseRbxStorageInCapturesCommon then props.capture.thumbnailKey
			else nil,

		ScaleType = props.scaleType or Enum.ScaleType.Crop,
		Size = UDim2.fromScale(1, 1),
		[React.Change.AbsoluteSize] = if not FFlagUseRbxStorageInCapturesCommon then callback2 else nil,
		[React.Event.Activated] = props.onActivated,
	}, {
		Overlay = props.overlay,
		VideoPreview = if FFlagUseRbxStorageInCapturesCommon and props.capture.type == CaptureType.Video and props.shouldUseMediaPlayer and props.mediaPlayerProps
			then React.createElement(MediaPlayer, props.mediaPlayerProps)
			elseif not FFlagUseRbxStorageInCapturesCommon and props.capture.type == CaptureType.Video
			then (if props.shouldUseMediaPlayer and props.mediaPlayerProps then React.createElement(MediaPlayer, props.mediaPlayerProps) else React.createElement("VideoFrame", {
				AnchorPoint = Vector2.new(0.5, 0.5),
				BackgroundTransparency = 1,
				Playing = props.isVideoPlaying == true,
				Position = UDim2.fromScale(0.5, 0.5),
				Size = size,
				Video = props.capture.contentId,
				[React.Event.Loaded] = callback,
			}))
			else nil,
	})
end

return CaptureItem