local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Popover = Foundation.Popover
local PopoverSide = Foundation.Enums.PopoverSide
local PopoverAlign = Foundation.Enums.PopoverAlign

local Localization = require(ExpChat.Localization)
local useIsChatBackgroundVisible = require(ExpChat.Stores.GetTransparencyStore.useIsChatBackgroundVisible)

local function DictationFTUX(props)
	local isOpen = useIsChatBackgroundVisible()
	local tokens = Foundation.Hooks.useTokens()

	local localization = Localization.useLocalization({
		longPressHint = "CoreScripts.TextChat.ChatWindow.HandFreeTranscriptionFTUX",
	})
	local longPressHint
	if localization.longPressHint and localization.longPressHint ~= "" then
		longPressHint = localization.longPressHint
	else
		longPressHint = "Hold to go hands free"
	end

	return React.createElement(Popover.Root, { isOpen = isOpen }, {
		Anchor = React.createElement(Popover.Anchor, { anchorRef = props.anchorRef }),
		Content = React.createElement(
			Popover.Content,
			{
				hasArrow = true,
				side = {
					position = PopoverSide.Top,
					offset = tokens.Size.Size_200,
				},
				align = PopoverAlign.Center,
				selectionGroup = false,
			},
			React.createElement(Foundation.View, {
				tag = "col gap-xsmall auto-xy padding-x-small padding-y-xsmall radius-small",
				backgroundStyle = tokens.Inverse.Surface.Surface_0,
				sizeConstraint = { MaxSize = Vector2.new(320, math.huge) },
				onActivated = props.onDismiss,
			}, {
				Title = React.createElement(Foundation.Text, {
					tag = "auto-xy text-body-medium text-wrap content-inverse-default",
					Text = longPressHint,
				}),
			})
		),
	})
end

return React.memo(DictationFTUX)