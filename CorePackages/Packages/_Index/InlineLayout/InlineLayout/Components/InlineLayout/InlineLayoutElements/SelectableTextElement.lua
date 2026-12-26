local parent = script:FindFirstAncestor("Components").Parent
local parent2 = parent.Parent
local InlineLayoutElements = script:FindFirstAncestor("InlineLayoutElements")

local Dash = require(parent2.Dash)
local Foundation = require(parent2.Foundation)
local React = require(parent2.React)

local BaseTextElement = require(InlineLayoutElements.BaseTextElement)
local getFontFace = require(parent.Utils.getFontFace)

local View = Foundation.View

local SelectableTextElement = {}

function mapProps(props)
	return Dash.omit(props, { "id", "EngineTags" })
end

local function TextElementWrapper(props)
	local fontFace = getFontFace(props.fontStyle)
	local textStyle = if typeof(props.textStyle) == "table" then props.textStyle else {}

	local v = typeof(props.viewTags) == "string" and { [props.viewTags] = true } or props.viewTags or {}

	return React.createElement(View, {
		tag = Dash.join({ ["size-full-0 auto-y"] = true }, v),
		LayoutOrder = props.LayoutOrder,
	}, {
		SelectableText = React.createElement("TextBox", {
			Text = props.Text,
			FontFace = fontFace,
			TextSize = props.fontStyle and props.fontStyle.FontSize,
			TextColor3 = textStyle.Color3,
			TextTransparency = textStyle.Transparency,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			TextEditable = false,
			ZIndex = 0,

			Size = UDim2.fromScale(1, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			TextWrapped = false,
			ClearTextOnFocus = false,
			RichText = false,
			TextXAlignment = Enum.TextXAlignment.Left,
		}),
	})
end

function SelectableTextElement.new(p)
	return BaseTextElement.new(TextElementWrapper, Dash.omit(p, { "EngineTags" }), mapProps)
end

return SelectableTextElement