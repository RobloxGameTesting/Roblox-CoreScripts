local Markdown = script:FindFirstAncestor("Markdown")
local parent = Markdown.Parent

local Types = require(Markdown.Types)
local React = require(parent.React)
local Dash = require(parent.Dash)
local InlineLayout = require(parent.InlineLayout)
local Flags = require(parent.MarkdownCore).Flags

local inlineLayout = InlineLayout.Components.InlineLayout
local mergeContexts = require(Markdown.Utils.mergeContexts)
local isInlineElement = InlineLayout.Utils.isInlineElement

local function renderInline(p, p2, p3)
	local recycledInlineLayout = p2.recycledInlineLayout
	if recycledInlineLayout then
		return React.createElement(recycledInlineLayout.InlineLayout, {
			HorizontalAlignment = if Flags.FFlagMarkdownTables then p3 else nil,
			VerticalPadding = UDim.new(0, 0),
			mergeText = true,
			elements = Dash.filter(
				p2.processChildren(p, mergeContexts(p2, { isInline = true })),
				recycledInlineLayout.isElement
			),
		})
	end
	return React.createElement(inlineLayout, {
		HorizontalAlignment = if Flags.FFlagMarkdownTables then p3 else nil,
		VerticalPadding = UDim.new(0, 0),
		Elements = Dash.filter(
			p2.processChildren(p, mergeContexts(p2, { isInline = true })),
			isInlineElement
		),
	})
end
return renderInline