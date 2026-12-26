local MomentsCreation = script:FindFirstAncestor("MomentsCreation")
local parent = MomentsCreation.Parent

local BuilderIcons = require(parent.BuilderIcons)
local Foundation = require(parent.Foundation)
local React = require(parent.React)

local Button = Foundation.Button
local HeaderBar = Foundation.HeaderBar
local IconButton = Foundation.IconButton
local OptionSelectorGroup = Foundation.OptionSelectorGroup
local ScrollView = Foundation.ScrollView
local SegmentedControl = Foundation.SegmentedControl
local Skeleton = Foundation.Skeleton
local Slider = Foundation.Slider
local Text = Foundation.Text
local Toggle = Foundation.Toggle
local View = Foundation.View

local ButtonVariant = Foundation.Enums.ButtonVariant
local FillBehavior = Foundation.Enums.FillBehavior
local InputPlacement = Foundation.Enums.InputPlacement
local InputSize = Foundation.Enums.InputSize
local OptionSelectorGroupSize = Foundation.Enums.OptionSelectorGroupSize
local Orientation = Foundation.Enums.Orientation
local Radius = Foundation.Enums.Radius
local SegmentedControlVariant = Foundation.Enums.SegmentedControlVariant
local Visibility = Foundation.Enums.Visibility

local useTokens = Foundation.Hooks.useTokens

local numberRange = NumberRange.new(0, 1)

local function SectionHeading(props)
	return React.createElement(Text, {
		LayoutOrder = props.layoutOrder,
		Text = props.text,
		tag = "auto-xy text-title-medium content-emphasis",
	})
end

local function ReframePanelView(props)
	local tokens = useTokens()
	local strings = props.strings

	local state, setState = React.useState(0)
	local onValueChanged = React.useCallback(function(selectedMode: string?)
		if selectedMode == nil or selectedMode == props.selectedMode then
			setState(function(x: number)
				return x + 1
			end)
			return
		end
		props.onModeSelected(selectedMode)
	end, { props.selectedMode, props.onModeSelected })

	local header
	if props.status ~= "failed" then
		header = React.createElement(View, {
			LayoutOrder = 1,
			tag = "size-full-0 auto-y",
			padding = {
				left = UDim.new(0, tokens.Padding.XLarge - tokens.Padding.Medium),
				right = UDim.new(0, tokens.Padding.XLarge - tokens.Padding.Medium),
			},
		}, {
			Bar = React.createElement(HeaderBar.Root, { hasBackground = false }, {
				Leading = React.createElement(HeaderBar.Leading, nil, {
					Row = React.createElement(
						View,
						{ tag = "row align-y-center gap-small auto-xy" },
						{
							Back = React.createElement(IconButton, {
								LayoutOrder = 1,
								icon = BuilderIcons.Icon.ChevronLargeLeft,
								size = InputSize.Medium,
								variant = ButtonVariant.Utility,
								onActivated = props.onBack,
								testId = "moments-reframe-back",
							}),
							Title = React.createElement(Text, {
								LayoutOrder = 2,
								Text = strings.title,
								tag = "auto-xy text-heading-small content-emphasis",
							}),
						}
					),
				}),
				Trailing = if props.status == "ready"
					then React.createElement(HeaderBar.Trailing, nil, {
						Save = React.createElement(Button, {
							text = strings.save,
							variant = ButtonVariant.Utility,
							size = InputSize.Medium,
							onActivated = props.onSave,
							testId = "moments-reframe-save",
						}),
					})
					else nil,
			}),
		})
	end

	local segments = {}
	for _, crop in props.crops do
		table.insert(segments, { id = crop.id, text = crop.label })
	end

	local crop = React.createElement(
		View,
		{ LayoutOrder = 1, tag = "col gap-small size-full-0 auto-y" },
		{
			Heading = React.createElement(SectionHeading, { text = strings.cropHeading, layoutOrder = 1 }),
			Control = React.createElement(
				View,
				{ LayoutOrder = 2, tag = "size-full-0 auto-y" },
				{
					Segments = React.createElement(SegmentedControl, {
						segments = segments,
						value = props.selectedCrop,
						onActivated = function(p)
							props.onCropSelected(tostring(p))
						end,
						size = InputSize.Medium,
						variant = SegmentedControlVariant.Stroke,
						fillBehavior = FillBehavior.Fill,
						isCircular = true,
						testId = "moments-reframe-crop",
					}),
				}
			),
		}
	)

	local children = {}
	for layoutOrder, mode in props.modes do
		children["Mode_" .. mode.id] = React.createElement(OptionSelectorGroup.Item, {
			LayoutOrder = layoutOrder,
			value = mode.id,
			label = mode.label,
			icon = mode.icon,
			isDisabled = mode.isDisabled,
			testId = "moments-reframe-mode-" .. mode.id,
		})
	end

	local elements = {
		Heading = React.createElement(SectionHeading, { text = strings.cameraHeading, layoutOrder = 1 }),
	}

	elements["Modes_" .. state] = React.createElement(OptionSelectorGroup.Root, {
		LayoutOrder = 2,
		value = props.selectedMode,
		onValueChanged = onValueChanged,
		orientation = Orientation.Vertical,
		size = OptionSelectorGroupSize.XSmall,
		testId = "moments-reframe-modes",
	}, children)

	local camera = React.createElement(
		View,
		{ LayoutOrder = 2, tag = "col gap-small size-full-0 auto-y" },
		elements
	)

	local adjust
	if props.showAdjustments then
		adjust = React.createElement(
			View,
			{ LayoutOrder = 3, tag = "col gap-small size-full-0 auto-y" },
			{
				Heading = React.createElement(
					View,
					{ LayoutOrder = 1, tag = "row flex-x-between align-y-center gap-small size-full-0 auto-y" },
					{
						Title = React.createElement(SectionHeading, { text = strings.adjustHeading, layoutOrder = 1 }),
						Reset = if props.showReset
							then React.createElement(Button, {
								LayoutOrder = 2,
								text = strings.reset,
								icon = BuilderIcons.Icon.ArrowSpinCounterClockwise,
								variant = ButtonVariant.Utility,
								size = InputSize.XSmall,
								onActivated = props.onReset,
								testId = "moments-reframe-reset",
							})
							else nil,
					}
				),

				Distance = if props.showDistance
					then React.createElement(
						View,
						{ LayoutOrder = 2, tag = "col gap-xxsmall size-full-0 auto-y" },
						{
							Label = React.createElement(Text, {
								LayoutOrder = 1,
								Text = strings.distance,
								tag = "auto-xy text-title-small content-default",
							}),
							Row = React.createElement(
								View,
								{ LayoutOrder = 2, tag = "row align-y-center gap-small size-full-0 auto-y" },
								{
									Close = React.createElement(Text, {
										LayoutOrder = 1,
										Text = strings.distanceClose,
										tag = "auto-xy text-caption-small content-default",
									}),
									SliderSlot = React.createElement(
										View,
										{ LayoutOrder = 2, tag = "grow auto-y" },
										{
											Slider = React.createElement(Slider, {
												value = props.distance,
												range = numberRange,
												step = 0.01,
												knobVisibility = Visibility.Always,
												onValueChanged = props.onDistanceChanged,
												testId = "moments-reframe-distance",
											}),
										}
									),
									Far = React.createElement(Text, {
										LayoutOrder = 3,
										Text = strings.distanceFar,
										tag = "auto-xy text-caption-small content-default",
									}),
								}
							),
						}
					)
					else nil,

				Reverse = if props.showReverse
					then React.createElement(Toggle, {
						LayoutOrder = 3,
						label = strings.reverseDirection,
						isChecked = props.isReversed,
						onActivated = props.onReverseChanged,
						size = InputSize.Small,
						placement = InputPlacement.End,
						testId = "moments-reframe-reverse",
					})
					else nil,
			}
		)
	end

	local children2 = {}
	if props.status == "loading" then
		children2.Loading = React.createElement(View, {
			LayoutOrder = 1,
			Size = UDim2.new(1, 0, 0, 96),
			testId = "moments-reframe-loading",
		}, {
			Skeleton = React.createElement(Skeleton, { radius = Radius.Medium }),
		})
	elseif props.status == "ready" then
		children2.Sections = React.createElement(
			View,
			{ LayoutOrder = 1, tag = "col gap-xxlarge size-full-0 auto-y" },
			{
				Crop = crop,
				Camera = camera,
				Adjust = adjust,
			}
		)
	end

	return React.createElement(View, {
		LayoutOrder = props.layoutOrder,
		tag = "col size-full bg-surface-100",
		testId = "moments-reframe-panel",
	}, {
		Header = header,
		Scroll = React.createElement(ScrollView, {
			LayoutOrder = 2,
			flexItem = { FlexMode = Enum.UIFlexMode.Shrink },
			layout = { FillDirection = Enum.FillDirection.Vertical },
			scroll = {
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				CanvasSize = UDim2.fromScale(0, 0),
				ScrollingDirection = Enum.ScrollingDirection.Y,
			},
			tag = "size-full",
		}, {
			Content = React.createElement(View, {
				tag = "col size-full-0 auto-y",
				padding = {
					top = UDim.new(0, tokens.Padding.XSmall),
					bottom = UDim.new(0, tokens.Padding.XLarge),
					left = UDim.new(0, tokens.Padding.XLarge),
					right = UDim.new(0, tokens.Padding.XLarge),
				},
			}, children2),
		}),
	})
end

return ReframePanelView