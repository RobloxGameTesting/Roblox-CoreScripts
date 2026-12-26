local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local ChatBubbleContainer = require(script.Parent.Bubble.ChatBubbleContainer)
local React = require(parent.React)
local GetTextSize = require(parent.Style).GetTextSize
local UIBlox = require(parent.UIBlox)
local useStyle = UIBlox.Core.Style.useStyle
local Cryo = require(parent.Cryo)

local useTokens = require(parent.Foundation).Hooks.useTokens

local FFlagAppChatEnableAutotranslation = require(AppChat.Flags.FFlagAppChatEnableAutotranslation)

local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local View = Foundation.View
local Text = Foundation.Text
local Divider = Foundation.Divider
local DividerVariant = Foundation.Enums.DividerVariant

local v = {
	text = "",
	maxWidth = 0,
	innerPadding = 0,
	isIncoming = false,
	hasTail = false,
	LayoutOrder = 0,
	isPending = false,
	isUnfiltered = false,
	isRepliedTo = false,
	isPressed = false,
	isLastMessageInMessageGroup = false,
	[React.Change.AbsoluteSize] = function() end,
}

function PlainText(p)
	local joined = Cryo.Dictionary.join(v, p)

	local tokens = useTokens()
	local style = useStyle()
	local maxWidth = joined.maxWidth
	local innerPadding = joined.innerPadding
	local x = math.max(0, maxWidth - innerPadding)
	local body = style.Font.Body
	local textSize = joined.textSize or style.Font.BaseSize * body.RelativeSize
	local text = joined.text
	local font = joined.font or body.Font
	local isRepliedTo = joined.isRepliedTo
	local vector2 = Vector2.new(x, if isRepliedTo then textSize * 3 else math.huge)

	local textSize2 = GetTextSize(text, textSize, font, vector2, { addTemporaryPadding = false })

	local joinedIsRepliedTo = joined.isRepliedTo

	local color
	if joinedIsRepliedTo then
		color = style.Theme.TextDefault.Color
	elseif not joined.isIncoming then
		color = Color3.new(1, 1, 1)
	else
		color = tokens.Color.Content.Emphasis.Color3
	end

	local sizeConstraint = if FFlagAppChatEnableAutotranslation
		then React.useMemo(function()
			return {
				MinSize = Vector2.new(0, 0),
				MaxSize = Vector2.new(math.huge, if isRepliedTo then textSize * 3 else math.huge),
			}
		end, { isRepliedTo, joined.textSize })
		else nil

	local sizeConstraint2 = if FFlagAppChatEnableAutotranslation
		then React.useMemo(function()
			return {
				MinSize = Vector2.new(0, 0),
				MaxSize = Vector2.new(x or maxWidth, math.huge),
			}
		end, { x, maxWidth })
		else nil

	if FFlagAppChatEnableAutotranslation and joined.translatedText then
		local v2 = {
			TextColor3 = color,
			FontFace = normalizeFontFace(font),
			TextSize = textSize,
			TextTransparency = joined.isPending and style.Theme.TextMuted.Transparency or 0,
			sizeConstraint = sizeConstraint,
		}
		return React.createElement(ChatBubbleContainer, {
			isIncoming = joined.isIncoming,
			hasTail = joined.hasTail,
			isPending = joined.isPending,
			padding = {
				top = UDim.new(0, innerPadding),
				bottom = UDim.new(0, innerPadding),
				left = UDim.new(0, innerPadding + 2),
				right = UDim.new(0, innerPadding + 2),
			},
			LayoutOrder = joined.LayoutOrder,
			isRepliedTo = joined.isRepliedTo,
			isPressed = joined.isPressed,
			[React.Change.AbsoluteSize] = joined[React.Change.AbsoluteSize],
			isLastMessageInMessageGroup = joined.isLastMessageInMessageGroup,
			bubbleRef = joined.bubbleRef,
		}, {
			Wrapper = React.createElement(View, {
				tag = "auto-xy col gap-xsmall",
				sizeConstraint = sizeConstraint2,
			}, {
				textContent = React.createElement(
					Text,
					Cryo.Dictionary.union(v2, {
						Text = text,
						LayoutOrder = 1,
						tag = {
							["text-align-x-left text-align-y-top auto-xy text-wrap content-muted text-body-small"] = true,
							["text-truncate-end"] = isRepliedTo,
							["text-truncate-none"] = not isRepliedTo,
						},
					})
				),
				Divider = React.createElement(
					View,
					{
						tag = "size-0 self-stretch auto-y",
						LayoutOrder = 2,
					},
					React.createElement(Divider, { variant = DividerVariant.Default })
				),
				translatedTextContent = React.createElement(
					Text,
					Cryo.Dictionary.union(v2, {
						Text = joined.translatedText,
						LayoutOrder = 3,
						tag = {
							["text-align-x-left text-align-y-top auto-xy text-wrap"] = true,
							["text-truncate-none"] = not isRepliedTo,
							["text-truncate-end"] = isRepliedTo,
						},
					})
				),
			}),
		})
	end
	return React.createElement(ChatBubbleContainer, {
		isIncoming = joined.isIncoming,
		hasTail = joined.hasTail,
		isPending = joined.isPending,
		padding = {
			top = UDim.new(0, innerPadding),
			bottom = UDim.new(0, innerPadding),
			left = UDim.new(0, innerPadding + 2),
			right = UDim.new(0, innerPadding + 2),
		},
		LayoutOrder = joined.LayoutOrder,
		isRepliedTo = joined.isRepliedTo,
		isPressed = joined.isPressed,
		[React.Change.AbsoluteSize] = joined[React.Change.AbsoluteSize],
		isLastMessageInMessageGroup = joined.isLastMessageInMessageGroup,
		bubbleRef = joined.bubbleRef,
	}, {
		textContent = React.createElement("TextLabel", {
			Text = text,
			TextXAlignment = Enum.TextXAlignment.Left,
			BackgroundTransparency = 1,
			TextColor3 = color,
			AutomaticSize = Enum.AutomaticSize.XY,
			FontFace = normalizeFontFace(font),
			TextSize = textSize,
			Size = UDim2.fromOffset(math.ceil(textSize2.X), math.ceil(textSize2.Y)),
			TextTransparency = joined.isPending and style.Theme.TextMuted.Transparency or 0,
			TextYAlignment = Enum.TextYAlignment.Top,
			TextTruncate = if isRepliedTo then Enum.TextTruncate.AtEnd else nil,
			TextWrapped = true,
		}, {
			SizeConstraint = React.createElement("UISizeConstraint", {
				MaxSize = Vector2.new(
					x or maxWidth,
					if isRepliedTo then textSize * 3 else math.huge
				),
			}),
		}),
	})
end

return PlainText