local CorePackages = game:GetService("CorePackages")
local Packages = CorePackages.Packages
local React = require(Packages.React)
local Foundation = require(Packages.Foundation)

local function LuauHeapHelpView(props)
	local button = React.createElement(Foundation.IconButton, {
		icon = Foundation.Enums.IconName.CircleI,
		size = Foundation.Enums.InputSize.XSmall,
		variant = Foundation.Enums.ButtonVariant.Utility,
		onActivated = props.onToggle,
		ref = props.anchorRef,
		testId = "--luau-heap-help-button",
	})
	return React.createElement(Foundation.Popover.Root, {
		isOpen = props.isOpen,
		testId = "--luau-heap-help",
	}, {
		Trigger = if props.isOpen
			then button
			else React.createElement(Foundation.Tooltip, {
				title = `About {props.title}`,
				side = Foundation.Enums.PopoverSide.Bottom,
				align = Foundation.Enums.PopoverAlign.End,
				testId = "--luau-heap-help-tooltip",
			}, { Button = button }),
		Anchor = React.createElement(Foundation.Popover.Anchor, { anchorRef = props.anchorRef }),
		Content = React.createElement(Foundation.Popover.Content, {
			side = Foundation.Enums.PopoverSide.Bottom,
			align = Foundation.Enums.PopoverAlign.End,
			hasArrow = false,
			onPressedOutside = props.onClose,
			ref = props.focusRef,
		}, {
			Body = React.createElement(Foundation.View, {
				Size = UDim2.fromOffset(props.width, 0),
				tag = "col gap-small auto-y padding-medium",
			}, {
				Header = React.createElement(
					Foundation.View,
					{ tag = "row align-y-center gap-small size-full-0 auto-y", LayoutOrder = 1 },
					{
						Title = React.createElement(Foundation.Text, {
							Text = props.title,
							tag = "fill size-0-0 auto-y text-label-small text-wrap text-align-x-left content-default",
							LayoutOrder = 1,
						}),
						Close = if props.showClose
							then React.createElement(Foundation.IconButton, {
								icon = Foundation.Enums.IconName.X,
								size = Foundation.Enums.InputSize.XSmall,
								variant = Foundation.Enums.ButtonVariant.Utility,
								onActivated = props.onClose,
								LayoutOrder = 2,
								testId = "--luau-heap-help-close",
							})
							else nil,
					}
				),

				Explanation = React.createElement(Foundation.ScrollView, {
					Size = UDim2.new(1, 0, 0, props.textHeight),
					scroll = {
						AutomaticCanvasSize = Enum.AutomaticSize.Y,

						CanvasSize = UDim2.fromOffset(0, props.contentHeight),
						ScrollingDirection = Enum.ScrollingDirection.Y,
					},
					selection = { Selectable = true },
					scrollingFrameRef = props.scrollRef,
					layout = { FillDirection = Enum.FillDirection.Vertical, SortOrder = Enum.SortOrder.LayoutOrder },
					LayoutOrder = 2,
					testId = "--luau-heap-help-explanation",
				}, {
					Text = React.createElement(Foundation.Text, {
						Text = props.text,
						tag = "size-full-0 auto-y text-body-small text-wrap text-align-x-left text-align-y-top content-default",
					}),
				}),
			}),
		}),
	})
end

return LuauHeapHelpView