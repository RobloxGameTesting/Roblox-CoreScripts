local AvatarExperienceUIKit = script:FindFirstAncestor("AvatarExperienceUIKit")
local parent = AvatarExperienceUIKit.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local Popover = Foundation.Popover
local PopoverAlign = Foundation.Enums.PopoverAlign
local Radius = Foundation.Enums.Radius
local FFlagAXTooltipAlignAndMaxWidth = require(parent.AvatarExperienceFlags).FFlagAXTooltipAlignAndMaxWidth

local udims = {
	Top = UDim2.fromScale(0.5, 0),
	Bottom = UDim2.fromScale(0.5, 1),
	Left = UDim2.fromScale(0, 0.5),
	Right = UDim2.fromScale(1, 0.5),
}

local byPopoverSide = {
	Top = { Position = UDim2.fromScale(0, 0), Size = UDim2.fromScale(1, 0) },
	Bottom = { Position = UDim2.fromScale(0, 1), Size = UDim2.fromScale(1, 0) },
	Left = { Position = UDim2.fromScale(0, 0), Size = UDim2.fromScale(0, 1) },
	Right = { Position = UDim2.fromScale(1, 0), Size = UDim2.fromScale(0, 1) },
}

local function AXTooltip(props)
	local tokens = useTokens()
	local ref = if FFlagAXTooltipAlignAndMaxWidth then React.useRef(nil) else nil

	return React.createElement(Popover.Root, { isOpen = props.isOpen }, {
		AXTooltipAnchorEdge = if FFlagAXTooltipAlignAndMaxWidth and props.align
			then React.createElement("Frame", {
				BackgroundTransparency = 1,
				Position = byPopoverSide[props.popoverSide].Position,
				Size = byPopoverSide[props.popoverSide].Size,
				ref = ref,
			})
			else nil,

		AXTooltipAnchor = React.createElement(Popover.Anchor, {
			anchorRef = if FFlagAXTooltipAlignAndMaxWidth and props.align then ref else nil,
			Position = udims[props.popoverSide],
		}),
		AXTooltipContent = React.createElement(Popover.Content, {
			align = if FFlagAXTooltipAlignAndMaxWidth and props.align then props.align else PopoverAlign.Center,
			side = props.popoverSide,
			backgroundStyle = tokens.Color.System.Contrast,
			radius = Radius.Medium,
		}, {
			AXTooltipTextFrame = React.createElement(
				Foundation.View,
				{ tag = "col gap-xsmall padding-y-small padding-x-medium auto-xy" },
				{
					AXTooltipTitle = React.createElement(Foundation.Text, {
						Text = props.tooltipText,
						Size = if props.maxWidth then UDim2.new(0, props.maxWidth, 0, 0) else nil,
						tag = props.maxWidth and "auto-y text-title-medium content-inverse-emphasis"
							or "auto-xy text-title-medium content-inverse-emphasis",

						TextWrapped = if props.maxWidth then true else nil,
					}),
				}
			),

			AXTooltipOverlayButton = React.createElement("TextButton", {
				Transparency = 1,
				[React.Event.Activated] = props.onTooltipActivated,
				Size = UDim2.fromScale(1, 1),
			}),
		}),
	})
end

return AXTooltip