local CoreGui = game:GetService("CoreGui")
local ExpChat = script:FindFirstAncestor("ExpChat")
local TextChatService = game:GetService("TextChatService")
local TextService = game:GetService("TextService")

local getAbsolutePaddingbyDimension = require(ExpChat.BubbleChat.Helpers.getAbsolutePaddingbyDimension)
local getFFlagExpChatAlwaysRunTCS = require(ExpChat.Parent.SharedFlags).getFFlagExpChatAlwaysRunTCS

local function fn(text: string, props)
	local richTextSizingLabel = Instance.new("ScreenGui")
	richTextSizingLabel.Enabled = false
	richTextSizingLabel.Name = "RichTextSizingLabel"
	richTextSizingLabel.Parent = CoreGui

	local textLabel = Instance.new("TextLabel")
	textLabel.TextWrapped = true
	textLabel.RichText = true
	textLabel.Parent = richTextSizingLabel
	textLabel.Text = text
	textLabel.TextSize = props.TextSize

	if props.FontFace then
		textLabel.FontFace = props.FontFace
	else
		textLabel.Font = props.Font
	end
	textLabel.Size = UDim2.fromOffset(props.MaxWidth, 10000)

	local textBounds = textLabel.TextBounds

	richTextSizingLabel:Destroy()

	local vector2

	if props.UIPadding then
		local absolutePaddingbyDimension = getAbsolutePaddingbyDimension(props.UIPadding.PaddingLeft, textBounds.X)
		local absolutePaddingbyDimension2 = getAbsolutePaddingbyDimension(props.UIPadding.PaddingRight, textBounds.X)
		local absolutePaddingbyDimension3 = getAbsolutePaddingbyDimension(props.UIPadding.PaddingTop, textBounds.Y)
		local absolutePaddingbyDimension4 = getAbsolutePaddingbyDimension(props.UIPadding.PaddingBottom, textBounds.Y)

		vector2 = Vector2.new(
			(absolutePaddingbyDimension + absolutePaddingbyDimension2) * 2,
			absolutePaddingbyDimension3 + absolutePaddingbyDimension4
		)
	else
		local padding = props.Padding
		vector2 = Vector2.new(padding * 4, padding * 2)
	end

	return vector2 + textBounds
end

local function getTextBounds(text: string, props, p)
	if p == nil then
		p = TextChatService
	end
	if getFFlagExpChatAlwaysRunTCS() or p.ChatVersion == Enum.ChatVersion.TextChatService then
		return fn(text, props)
	end

	local textSize = TextService:GetTextSize(
		text,
		props.TextSize,
		props.Font,
		Vector2.new(props.MaxWidth, 10000)
	)
	local vector2 = Vector2.new(props.Padding * 4, props.Padding * 2)
	return textSize + vector2
end

return getTextBounds