local MomentsCreationFlow = script:FindFirstAncestor("MomentsCreationFlow")
local parent = MomentsCreationFlow.Parent

local BuilderIcons = require(parent.BuilderIcons)
local Dash = require(parent.Dash)
local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)

local Image = BuilderIcons.Icon.Image

local Icon = Foundation.Icon
local View = Foundation.View

local LoadableVideo = MomentsCommon.LoadableVideo

local useTokens = Foundation.Hooks.useTokens

local function CaptureView(props)
	local tokens = useTokens()

	if not props.capture then
		return React.createElement(
			View,
			{ tag = "bg-shift-200 radius-large size-full" },
			{
				EmptyState = React.createElement(Icon, {
					AnchorPoint = Vector2.new(0.5, 0.5),
					LayoutOrder = 2,
					name = Image,
					Position = UDim2.fromScale(0.5, 0.5),
					size = tokens.Size.Size_1200,
					style = tokens.Color.Shift.Shift_400,
				}),
			}
		)
	end

	return React.createElement(
		View,
		{ tag = "size-full" },
		{
			UIPadding = if props.scaleType == Enum.ScaleType.Fit
				then React.createElement("UIPadding", {
					PaddingTop = UDim.new(0, 0),
					PaddingBottom = UDim.new(0, 0),
					PaddingLeft = UDim.new(0, 0),
					PaddingRight = UDim.new(0, 0),
				})
				else nil,

			Overlay = React.createElement(React.Fragment, {}, props.children),

			VideoPreview = if props.capture.CaptureType == Enum.CaptureType.Video
				then React.createElement(LoadableVideo, {
					cornerRadius = tokens.Radius.Large,
					Looped = false,
					onLoaded = Dash.noop,
					onAbsoluteSizeChanged = props.onAbsoluteSizeChanged,
					onResolutionChanged = props.onResolutionChanged,
					Playing = true,
					renderOnFailed = props.onRenderFailed,
					Size = UDim2.fromScale(1, 1),
					scaleType = props.scaleType,
					videoRef = props.playbackController.videoRef,
				})
				else nil,

			ImagePreview = if props.capture.CaptureType == Enum.CaptureType.Screenshot
				then React.createElement("ImageLabel", {
					BackgroundTransparency = 1,
					ref = props.playbackController.imageRef,
					ScaleType = props.scaleType,
					Size = UDim2.fromScale(1, 1),
					[React.Change.AbsoluteSize] = props.onAbsoluteSizeChanged,
				})
				else nil,
		}
	)
end

return CaptureView