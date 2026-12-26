local InExperienceCloudPlay = script:FindFirstAncestor("InExperienceCloudPlay")
local parent = InExperienceCloudPlay.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local InputSize = Foundation.Enums.InputSize
local Popover = Foundation.Popover
local PopoverAlign = Foundation.Enums.PopoverAlign
local PopoverSide = Foundation.Enums.PopoverSide
local Text = Foundation.Text
local Toggle = Foundation.Toggle
local View = Foundation.View
local useScaledValue = Foundation.Hooks.useScaledValue
local useTokens = Foundation.Hooks.useTokens

local function RestyleTimerView(props)
	local tokens = useTokens()
	local scaledValue = useScaledValue(233)

	return React.createElement(Popover.Root, {
		isOpen = props.isPopoverOpen,
		testId = "restyle-timer-popover",
	}, {
		Anchor = React.createElement(Popover.Anchor, { LayoutOrder = props.layoutOrder }, {
			Chip = React.createElement(View, {
				tag = "row align-y-center gap-xsmall auto-x padding-x-medium radius-circle bg-over-media-0",
				Size = UDim2.fromOffset(0, props.buttonSize),
				onActivated = props.onChipActivated,
				onAbsoluteSizeChanged = props.onAreaChanged,
				onAbsolutePositionChanged = props.onAreaChanged,
				testId = "restyle-timer",
			}, {
				Label = React.createElement(Text, {
					tag = "auto-xy text-label-small content-emphasis",
					Text = props.text.restyle,
					LayoutOrder = 1,
				}),

				TimeLeft = if props.timeLeft
					then React.createElement(
						View,
						{ tag = "auto-xy", LayoutOrder = 2 },
						{
							Sizer = React.createElement(Text, {
								tag = "auto-xy text-label-small",
								Text = string.gsub(props.timeLeft, "%d", "0"),
								textStyle = {
									Color3 = tokens.Color.Content.Muted.Color3,
									Transparency = 1,
								},
								testId = "restyle-timer--time-sizer",
							}),
							Value = React.createElement(Text, {
								tag = "size-full text-label-small text-align-x-right content-muted",
								Text = props.timeLeft,
								testId = "restyle-timer--time",
							}),
						}
					)
					else nil,
			}),
		}),

		Content = React.createElement(Popover.Content, {
			side = {
				position = PopoverSide.Bottom,
				offset = tokens.Size.Size_300,
			},
			align = PopoverAlign.Start,
			hasArrow = false,
			backgroundStyle = tokens.Color.Surface.Surface_200,
			onPressedOutside = props.onPopoverClosed,
		}, {
			Body = React.createElement(View, {
				tag = "col gap-small auto-y padding-medium stroke-standard stroke-default radius-medium",
				Size = UDim2.fromOffset(scaledValue, 0),
			}, {
				Description = React.createElement(Text, {
					tag = "size-full-0 auto-y text-caption-small text-wrap text-align-x-left content-muted",
					Text = props.text.description,
					LayoutOrder = 1,
				}),
				TimeLeft = if props.timeLeft
					then React.createElement(
						View,
						{
							tag = "row flex-x-between align-y-center size-full-0 auto-y padding-medium radius-medium bg-shift-100",
							LayoutOrder = 2,
						},
						{
							Label = React.createElement(Text, {
								tag = "auto-xy text-label-small content-default",
								Text = props.text.timeLeft,
								LayoutOrder = 1,
							}),
							Value = React.createElement(Text, {
								tag = "auto-xy text-label-medium content-default",
								Text = props.timeLeft,
								LayoutOrder = 2,
							}),
						}
					)
					else nil,

				Restyle = React.createElement(
					View,
					{
						tag = "row flex-x-between align-y-center size-full-0 auto-y padding-medium radius-medium bg-shift-100",
						LayoutOrder = 3,
					},
					{
						Label = React.createElement(Text, {
							tag = "auto-xy text-label-small content-default",
							Text = props.text.restyle,
							LayoutOrder = 1,
						}),
						Toggle = React.createElement(Toggle, {
							label = "",
							size = InputSize.XSmall,
							isChecked = props.isRestyleEnabled,
							onActivated = props.onRestyleToggled,
							LayoutOrder = 2,
							testId = "restyle-timer-toggle",
						}),
					}
				),
			}),
		}),
	})
end

return RestyleTimerView