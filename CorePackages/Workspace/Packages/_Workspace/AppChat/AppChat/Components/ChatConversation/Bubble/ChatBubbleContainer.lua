local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local ColorSystem = UIBlox.Common.Style.ColorSystem
local Cryo = require(parent.Cryo)
local ChatBubbleEnum = require(script.Parent.ChatBubbleEnum)
local ChatBubbleGroupable = require(script.Parent.ChatBubbleGroupable)

local useStyle = UIBlox.Core.Style.useStyle
local useSelectedTheme = require(parent.RoactUtils).Hooks.useSelectedTheme
local RepliedToMarker = require(script.Parent.RepliedToMarker)
local FocusedBubbleContext = require(script.Parent.FocusedBubbleContext)

local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local useCursor = Foundation.Hooks.useCursor
local ColorMode = Foundation.Enums.ColorMode

local unfilteredMessageColorConfig = require(AppChat.Flags.unfilteredMessageColorConfig)
local FFlagAppChatConsoleFocusFixes = require(AppChat.Flags.FFlagAppChatConsoleFocusFixes)
local FFlagAppChatBubbleThemeTokens = require(AppChat.Flags.FFlagAppChatBubbleThemeTokens)
local FFlagAppChatEnableReactions = require(parent.SharedFlags).FFlagAppChatEnableReactions

local BUBBLE_VARIANTS = ChatBubbleEnum.BUBBLE_VARIANTS

local v = {
	isIncoming = false,
	hasTail = false,
	padding = 12,
	LayoutOrder = 0,
	isPending = false,
	isAssetCard = false,
	isRepliedTo = false,
	isPressed = false,
	isLastMessageInMessageGroup = false,
	[React.Change.AbsoluteSize] = function(_) end,
}

local function ChatBubbleContainer(p)
	local joined = Cryo.Dictionary.join(v, p)
	local tokens = useTokens()

	local selectionImageObject = useCursor(if FFlagAppChatConsoleFocusFixes then {
		radius = UDim.new(0, tokens.Size.Size_500),
	} else Foundation.Enums.CursorType.RoundedSlot)
	local style = useStyle()
	local children = joined.children or {}
	local isIncoming = joined.isIncoming
	local isPending = joined.isPending

	local selectedTheme = useSelectedTheme()

	local state, setState = React.useState(style.Theme.UIDefault)
	local focusedBubble = if FFlagAppChatEnableReactions then React.useContext(FocusedBubbleContext) else nil

	local function setBubbleStyle()
		local v
		if joined.isRepliedTo and FFlagAppChatBubbleThemeTokens then
			v = {
				Color = tokens.Color.Shift.Shift_200.Color3,
				Transparency = tokens.Color.Shift.Shift_200.Transparency,
			}
		elseif joined.isRepliedTo then
			v = {
				Color = if selectedTheme == string.lower(ColorMode.Light)
					then ColorSystem.Gray[30]
					else ColorSystem.Gray[90],
				Transparency = 0,
			}
		elseif joined.isAssetCard then
			v = {
				Color = tokens.Color.Shift.Shift_400.Color3,
				Transparency = tokens.Color.Shift.Shift_400.Transparency,
			}
		elseif isIncoming then
			v = {
				Color = tokens.Color.Shift.Shift_400.Color3,
				Transparency = tokens.Color.Shift.Shift_400.Transparency,
			}
		else
			v = {
				Color = tokens.Color.System.Emphasis.Color3,
				Transparency = tokens.Color.System.Emphasis.Transparency,
			}
		end

		setState(v)
	end

	local function setPressedBubbleStyle()
		if joined.isRepliedTo or joined.isPending then
			return
		end

		if FFlagAppChatBubbleThemeTokens then
			local v

			if isIncoming or joined.isAssetCard then
				local press = tokens.Color.State.Press
				v = {
					Color = press.Color3,
					Transparency = press.Transparency,
				}
			else
				v = {
					Color = tokens.Color.Extended.Blue.Blue_1000.Color3,
					Transparency = tokens.Color.Extended.Blue.Blue_1000.Transparency,
				}
			end

			setState(v)
			return
		end

		local v
		if isIncoming then
			v = {
				Color = if selectedTheme == string.lower(ColorMode.Light)
					then ColorSystem.Gray[50]
					else ColorSystem.Gray[70],
				Transparency = 0.35,
			}
		elseif not joined.isAssetCard then
			v = {
				Color = if selectedTheme == ColorMode.Light
					then unfilteredMessageColorConfig.UnfilteredMessagePressedLightColor3
					else unfilteredMessageColorConfig.UnfilteredMessagePressedDarkColor3,
				Transparency = unfilteredMessageColorConfig.UnfilteredMessageTransparency,
			}
		else
			v = {
				Color = if selectedTheme == string.lower(ColorMode.Light)
					then ColorSystem.Gray[50]
					else ColorSystem.Gray[70],
				Transparency = 0.4,
			}
		end

		setState(v)
	end

	React.useLayoutEffect(
		function()
			if joined.isPressed then
				setPressedBubbleStyle()
			else
				setBubbleStyle()
			end
		end,
		{
			joined.isPressed,
			joined.isRepliedTo,
			selectedTheme,
			isIncoming,
			isPending,
			joined.isAssetCard,
		}
	)

	local function getBubbleVariant(hasTail, isLastMessageInMessageGroup, isRepliedTo) -- 1 equivalent call inferred from this helper
		if hasTail and isLastMessageInMessageGroup or isRepliedTo then
			return BUBBLE_VARIANTS.SINGLE
		elseif hasTail then
			return BUBBLE_VARIANTS.TOP
		elseif isLastMessageInMessageGroup then
			return BUBBLE_VARIANTS.BOTTOM
		end
		return BUBBLE_VARIANTS.MIDDLE
	end

	local imageStyle = {
		Color3 = state.Color,
		Transparency = state.Transparency,
	}
	if focusedBubble then
		local color3 = tokens.Color.Surface.Surface_0.Color3
		local alpha = 1 - state.Transparency
		imageStyle = {
			Color3 = color3:Lerp(state.Color, alpha),
			Transparency = 0,
		}
	end

	return React.createElement(Foundation.View, {
		tag = "size-0-0 auto-xy",
		LayoutOrder = joined.LayoutOrder,
		BackgroundTransparency = 1,
		selection = {
			Selectable = not FFlagAppChatConsoleFocusFixes or not joined.isRepliedTo,
			SelectionImageObject = selectionImageObject,
		},
		layout = {
			FillDirection = Enum.FillDirection.Horizontal,
			HorizontalAlignment = isIncoming and Enum.HorizontalAlignment.Left or Enum.HorizontalAlignment.Right,
			Padding = UDim.new(0, ChatBubbleEnum.REPLIED_TO_MARKER_GAP),
		},
		ref = if FFlagAppChatConsoleFocusFixes then joined.bubbleRef else nil,
	}, {
		bubble = React.createElement(ChatBubbleGroupable, {
			alignment = isIncoming and Enum.HorizontalAlignment.Left or Enum.HorizontalAlignment.Right,
			children = children,
			imageStyle = imageStyle,
			layoutOrder = 1,
			padding = joined.padding,
			variant = if focusedBubble and focusedBubble.isUngrouped
				then BUBBLE_VARIANTS.SINGLE
				else getBubbleVariant(joined.hasTail, joined.isLastMessageInMessageGroup, joined.isRepliedTo), -- inferred equivalent call
		}),
		repliedToMarker = if joined.isRepliedTo
			then React.createElement(RepliedToMarker, {
				isIncoming = isIncoming,
				layoutOrder = if joined.isIncoming then 0 else 2,
			})
			else nil,
	})
end

return React.memo(ChatBubbleContainer)