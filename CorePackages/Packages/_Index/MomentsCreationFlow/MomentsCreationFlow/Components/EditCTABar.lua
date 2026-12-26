local MomentsCreationFlow = script:FindFirstAncestor("MomentsCreationFlow")
local parent = MomentsCreationFlow.Parent

local BuilderIcons = require(parent.BuilderIcons)
local Foundation = require(parent.Foundation)
local MomentsCommon = require(parent.MomentsCommon)
local React = require(parent.React)

local Icon = Foundation.Icon
local Text = Foundation.Text
local View = Foundation.View

local TextUppercaseALowercaseA = BuilderIcons.Icon.TextUppercaseALowercaseA
local ThreeBarsVerticalTrianglesHorizontal = BuilderIcons.Icon.ThreeBarsVerticalTrianglesHorizontal
local MusicNote = BuilderIcons.Icon.MusicNote

local GradientBackdrop = MomentsCommon.GradientBackdrop

local CreationFlowStateUpdated = require(MomentsCreationFlow.Actions.CreationFlowStateUpdated)

local useDeviceInsets = MomentsCommon.Hooks.useDeviceInsets
local useDispatch = MomentsCommon.Hooks.useDispatch
local useTokens = Foundation.Hooks.useTokens

local CreationFlowContext = require(MomentsCreationFlow.Context.CreationFlowContext)

local CreationFlowState = require(MomentsCreationFlow.Enums.CreationFlowState)

local CreationFlowLocalization = require(MomentsCreationFlow.Enums.CreationFlowLocalization)
local EventNames = require(MomentsCreationFlow.Analytics.EventNames)

local function EditCTABar(props)
	local deviceInsets = useDeviceInsets()
	local tokens = useTokens()
	local creationFlow = React.useContext(CreationFlowContext)

	local dispatch = useDispatch()
	local size, setSize = React.useBinding(UDim2.fromScale(1, 0))

	local onAbsoluteSizeChanged = React.useCallback(function(guiObject)
		setSize(UDim2.new(0, 1.5 * guiObject.AbsoluteSize.X, 1, 0))
	end, {})

	local onActivated = React.useCallback(function()
		dispatch(CreationFlowStateUpdated(CreationFlowState.Trimming))
		creationFlow.fireEvent(EventNames.EditingFlowTrimButtonPressed)
	end)

	local onActivated2 = React.useCallback(function()
		dispatch(CreationFlowStateUpdated(CreationFlowState.Music))
		creationFlow.fireEvent(EventNames.EditingFlowMusicButtonPressed)
	end)

	local onActivated3 = React.useCallback(function()
		dispatch(CreationFlowStateUpdated(CreationFlowState.TextOverlay))
		creationFlow.fireEvent(EventNames.EditingFlowTextOverlayButtonPressed)
	end)

	return React.createElement(View, {
		tag = "auto-x anchor-center-right position-center-right size-0-full",
		ZIndex = props.zIndex,
	}, {
		GradientBackdrop = React.createElement(GradientBackdrop, {
			color3 = tokens.Color.Common.Scrim.Color3,
			rotation = 180,
			size = size,
		}),

		EditCTABar = React.createElement(View, {
			tag = "align-x-right align-y-center anchor-center-right auto-x col gap-small position-center-right size-0-full",
			onAbsoluteSizeChanged = onAbsoluteSizeChanged,
		}, {
			Padding = React.createElement("UIPadding", {
				PaddingLeft = UDim.new(0, tokens.Padding.Large),
				PaddingRight = UDim.new(0, deviceInsets.right + tokens.Padding.Large),
			}),

			TrimCTAButton = if props.captureType == Enum.CaptureType.Video
				then React.createElement(View, {
					LayoutOrder = 1,
					onActivated = onActivated,
					tag = "align-x-right align-y-center auto-xy row gap-medium padding-xsmall radius-medium",
				}, {
					Icon = React.createElement(Icon, {
						name = ThreeBarsVerticalTrianglesHorizontal,
						LayoutOrder = 2,
						size = Foundation.Enums.IconSize.Large,
					}),

					Text = if props.showText
						then React.createElement(Text, {
							LayoutOrder = 1,
							tag = "auto-xy text-label-medium content-emphasis",
							Text = creationFlow.getLocalization(CreationFlowLocalization.EditingCtaTrimming),
						})
						else nil,
				})
				else nil,

			MusicCTAButton = if props.captureType == Enum.CaptureType.Video or props.captureType == Enum.CaptureType.Screenshot
				then React.createElement(View, {
					LayoutOrder = 2,
					onActivated = onActivated2,
					tag = "align-x-right align-y-center auto-xy row gap-medium padding-xsmall radius-medium",
				}, {
					Icon = React.createElement(Icon, {
						name = MusicNote,
						LayoutOrder = 2,
						size = Foundation.Enums.IconSize.Large,
					}),

					Text = if props.showText
						then React.createElement(Text, {
							LayoutOrder = 1,
							tag = "auto-xy text-label-medium content-emphasis",
							Text = creationFlow.getLocalization(CreationFlowLocalization.EditingCtaMusic),
						})
						else nil,
				})
				else nil,

			TextOverlayCTAButton = if props.captureType == Enum.CaptureType.Video
				then React.createElement(View, {
					LayoutOrder = 3,
					onActivated = onActivated3,
					tag = "align-x-right align-y-center auto-xy row gap-medium padding-xsmall radius-medium",
				}, {
					Icon = React.createElement(Icon, {
						name = TextUppercaseALowercaseA,
						LayoutOrder = 2,
						size = Foundation.Enums.IconSize.Large,
					}),

					Text = if props.showText
						then React.createElement(Text, {
							LayoutOrder = 1,
							tag = "auto-xy text-label-medium content-emphasis",
							Text = creationFlow.getLocalization(CreationFlowLocalization.EditingCtaTextOverlay),
						})
						else nil,
				})
				else nil,
		}),
	})
end

return EditCTABar