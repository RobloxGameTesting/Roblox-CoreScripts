local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)

local Badge = Foundation.Badge
local Checkbox = Foundation.Checkbox
local Text = Foundation.Text
local View = Foundation.View

local GradientBackdrop = MomentsCommon.Components.GradientBackdrop

local getCaptureContent = require(MomentsCreation.Capture.getCaptureContent)
local getFormatTime = require(MomentsCreation.Utils.getFormatTime)
local isDmrReady = require(MomentsCreation.Capture.isDmrReady)

local FFlagMomentsGalleryCaptureOverlayUpdate = require(MomentsCreation.Flags.FFlagMomentsGalleryCaptureOverlayUpdate)
local FFlagMomentsReframeTool = require(MomentsCreation.Flags.FFlagMomentsReframeTool)

local useCallback = React.useCallback
local useMemo = React.useMemo
local useTokens = Foundation.Hooks.useTokens

local function CaptureItem(props)
	local tokens = useTokens()

	local result = false
	if FFlagMomentsReframeTool then
		result = useMemo(function()
			return props.dmrTagLabel ~= nil and isDmrReady(props.capture)
		end, { props.dmrTagLabel, props.capture })
	end

	local onActivated = useCallback(function()
		props.onActivated(props.capture)
	end, { props.capture, props.onActivated })

	return React.createElement(View, {
		onActivated = onActivated,
		stateLayer = { affordance = Foundation.Enums.StateLayerAffordance.None },
		tag = "size-full",
		ZIndex = props.zIndex,
	}, {
		GradientBackdrop = React.createElement(GradientBackdrop, {
			anchorPoint = Vector2.new(0, 1),
			color3 = tokens.Color.Common.Scrim.Color3,
			position = UDim2.fromScale(0, 1),
			rotation = 270,
			size = UDim2.fromScale(1, 1),
			startingTransparency = 0.6,
			zIndex = 2,
		}),

		Overlay = React.createElement(View, {
			tag = {
				["size-full padding-small"] = FFlagMomentsGalleryCaptureOverlayUpdate,
				["size-full padding-medium"] = not FFlagMomentsGalleryCaptureOverlayUpdate,
			},
			ZIndex = 3,
		}, {
			SelectedIndicator = if props.selected
				then React.createElement(Checkbox, {
					AnchorPoint = Vector2.new(1, 0),
					isChecked = true,
					label = "",
					onActivated = function(_: boolean)
						onActivated()
					end,
					Position = UDim2.fromScale(1, 0),
					size = if FFlagMomentsGalleryCaptureOverlayUpdate
						then Foundation.Enums.InputSize.XSmall
						else Foundation.Enums.InputSize.Small,
				})
				else nil,

			DmrTag = if FFlagMomentsReframeTool and result
				then React.createElement(Badge, {
					size = Foundation.Enums.BadgeSize.XSmall,
					testId = "moments-capture-item-dmr-tag",
					text = props.dmrTagLabel,
					variant = Foundation.Enums.BadgeVariant.OverMedia,
				})
				else nil,

			TimeLengthShadow = if FFlagMomentsGalleryCaptureOverlayUpdate and props.capture.CaptureType == Enum.CaptureType.Video
				then React.createElement(Text, {
					AnchorPoint = Vector2.new(1, 1),
					Position = UDim2.new(1, 0, 1, 1),
					tag = "auto-xy text-label-medium",
					Text = getFormatTime(props.capture.TimeLength),
					textStyle = tokens.Color.Common.Shadow,
					ZIndex = 1,
				})
				else nil,

			TimeLength = if props.capture.CaptureType == Enum.CaptureType.Video
				then React.createElement(Text, {
					tag = "position-bottom-right anchor-bottom-right auto-xy text-label-medium content-emphasis",
					Text = getFormatTime(props.capture.TimeLength),
					ZIndex = if FFlagMomentsGalleryCaptureOverlayUpdate then 2 else nil,
				})
				else nil,
		}),

		CaptureThumbnail = React.createElement("ImageLabel", {
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			ImageContent = getCaptureContent(props.capture),
			ScaleType = Enum.ScaleType.Crop,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 1,
		}),
	})
end

return CaptureItem