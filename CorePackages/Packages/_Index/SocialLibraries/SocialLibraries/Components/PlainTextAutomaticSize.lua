local SocialLibraries = script:FindFirstAncestor("SocialLibraries")
local dependencies = require(SocialLibraries.dependencies)
local ChatBubbleContainerAutomaticSize = require(script.Parent.ChatBubbleContainerAutomaticSize)
local Roact = dependencies.Roact
local withStyle = dependencies.UIBlox.Style.withStyle
local normalizeFontFace = dependencies.Foundation.Utility.normalizeFontFace
local useTextBounds = require(SocialLibraries.Utils.useTextBounds)

game:DefineFastFlag("FixPlainTextAutomaticSizeClippingText", false)

local fixPlainTextAutomaticSizeClippingText = game:GetFastFlag("FixPlainTextAutomaticSizeClippingText")

local v = {
	text = "",
	maxWidth = 0,
	innerPadding = 0,
	isIncoming = false,
	hasTail = false,
	LayoutOrder = 0,
	isPending = false,
	[Roact.Change.AbsoluteSize] = function() end,
}

local function TextContent(props)
	local textBounds = useTextBounds(props.text, props.font, props.textSize, props.contentMaxWidth)
	local vector = textBounds or Vector2.new(0, props.textSize)

	return Roact.createElement("TextLabel", {
		Text = props.text,
		TextXAlignment = Enum.TextXAlignment.Left,
		BackgroundTransparency = 1,
		TextColor3 = props.textColor3,
		AutomaticSize = Enum.AutomaticSize.XY,
		FontFace = normalizeFontFace(props.font),
		TextSize = props.textSize,
		Size = fixPlainTextAutomaticSizeClippingText and UDim2.fromOffset(math.ceil(vector.X), math.ceil(vector.Y))
			or UDim2.new(0, vector.X, 0, vector.Y),
		TextTransparency = props.textTransparency,
		TextYAlignment = Enum.TextYAlignment.Top,
		TextWrapped = true,
	}, {
		SizeConstraint = Roact.createElement("UISizeConstraint", {
			MaxSize = Vector2.new(props.contentMaxWidth, math.huge),
		}),
	})
end

local function PlainText(props)
	return withStyle(function(p)
		local maxWidth = props.maxWidth or v.maxWidth
		local innerPadding = props.innerPadding or v.innerPadding
		local contentMaxWidth = math.max(0, maxWidth - innerPadding)
		local body = p.Font.Body
		local textSize = props.textSize or p.Font.BaseSize * body.RelativeSize
		local text = props.text or v.text
		local font = props.font or body.Font

		return Roact.createElement(ChatBubbleContainerAutomaticSize, {
			isIncoming = props.isIncoming or v.isIncoming,
			hasTail = props.hasTail or v.hasTail,
			isPending = props.isPending or v.isPending,
			padding = innerPadding,
			LayoutOrder = props.LayoutOrder or v.LayoutOrder,
			[Roact.Change.AbsoluteSize] = props[Roact.Change.AbsoluteSize] or v[Roact.Change.AbsoluteSize],
		}, {
			textContent = Roact.createElement(TextContent, {
				text = text,
				font = font,
				textSize = textSize,
				contentMaxWidth = contentMaxWidth,
				textColor3 = p.Theme.TextEmphasis.Color,
				textTransparency = props.isPending and p.Theme.TextMuted.Transparency or 0,
			}),
		})
	end)
end

return PlainText