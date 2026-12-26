local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local Cryo = require(parent.Cryo)
local Foundation = require(parent.Foundation)
local GetTextSize = require(parent.Style).GetTextSize
local Enums = Foundation.Enums

local useMessageFtuxTooltip = require(script.Parent.useMessageFtuxTooltip)
local MessageFtuxTooltipVariant = require(script.Parent.MessageFtuxTooltipVariant)

local v = {
	variant = MessageFtuxTooltipVariant.None,
	isReversed = false,
}

local function fn(p)
	local union = Cryo.Dictionary.union(v, p)
	local tokens = Foundation.Hooks.useTokens()
	local messageFtuxTooltip = useMessageFtuxTooltip(union.variant)
	local state, setState = React.useState(false)
	local isOpen, setIsOpen = React.useState(false)

	React.useEffect(function()
		local titleSmall = tokens.Typography.TitleSmall
		local x = GetTextSize(messageFtuxTooltip.text, titleSmall.FontSize, titleSmall.Font, Vector2.new(10000, 10000)).X
			+ tokens.Padding.Small * 2
		setState(
			if union.messageRef.current then x > union.messageRef.current.AbsoluteSize.X else false
		)
		setIsOpen(true)
	end, { messageFtuxTooltip.text, tokens, union.messageRef })

	local position, offset = React.useMemo(function()
		local v
		if state then
			v = if union.isReversed then Enums.PopoverAlign.Start else Enums.PopoverAlign.End
		elseif union.isReversed then
			v = Enums.PopoverAlign.End
		else
			v = Enums.PopoverAlign.Start
		end
		if state then
			return v, 0
		end
		local v2 = if union.isReversed then tokens.Padding.Medium else -tokens.Padding.Medium
		return v, v2
	end, { state, union.isReversed, tokens })

	if not messageFtuxTooltip.isDismissed then
		return (React.createElement(Foundation.Popover.Root, { isOpen = isOpen }, {
			Anchor = React.createElement(Foundation.Popover.Anchor, { anchorRef = union.messageRef }),
			Content = React.createElement(Foundation.Popover.Content, {
				side = {
					position = Foundation.Enums.PopoverSide.Bottom,
					offset = -tokens.Padding.Small,
				},
				align = {
					position = position,
					offset = offset,
				},
				hasArrow = true,
				radius = Foundation.Enums.Radius.Small,
				backgroundStyle = tokens.Color.Content.Emphasis,
				onPressedOutside = messageFtuxTooltip.handleDismiss,
			}, {
				TooltipText = React.createElement(Foundation.Text, {
					tag = "auto-xy padding-x-small padding-y-xsmall text-title-small content-inverse-emphasis",
					Text = messageFtuxTooltip.text,
				}),
			}),
		}))
	end
	return nil
end

local function fn2(props)
	if (props.variant or v.variant) == MessageFtuxTooltipVariant.None then
		return nil
	end
	return (React.createElement(fn, props))
end

return React.memo(fn2)