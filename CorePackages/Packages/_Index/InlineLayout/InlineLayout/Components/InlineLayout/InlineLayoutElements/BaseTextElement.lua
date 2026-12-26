local parent = script:FindFirstAncestor("Components").Parent
local parent2 = parent.Parent

local React = require(parent2.React)
local Dash = require(parent2.Dash)

local isCli = require(parent2.MarkdownCore).Utils.isCli
local TextSplitBy = require(parent.Enums.TextSplitBy)

local SplitText = require(parent.Utils.SplitText)
local Types = require(parent.Types)
local escape = require(parent2.MarkdownCore).Utils.Escape

local InlineElementType = require(parent.Utils.InlineElementType)
local getFontFace = require(parent.Utils.getFontFace)

local join = Dash.join

local set = {}

local function formatTextWithEngineTag(p: string, p2): string -- 1 equivalent call inferred from this helper
	local reduced = Dash.reduce(p2.attributes, function(p, text, p3): string
		local text2 = string.find(text, '"') and "'" or '"'
		return `{p} {p3}={text2}{text}{text2}`
	end, "")
	return `<{p2.name}{reduced}>{p}</{p2.name}>`
end

local function getRichText(text: string, engineTags) -- 2 equivalent calls inferred from this helper
	local escapedRichFormatting = escape.escapeRichFormatting(text)
	escapedRichFormatting = Dash.reduce(engineTags, function(a, b)
		return formatTextWithEngineTag(a, b) -- inferred equivalent call
	end, escapedRichFormatting)

	return escapedRichFormatting
end

local BaseTextElement = {}
BaseTextElement.__index = BaseTextElement
BaseTextElement.__type = InlineElementType

function BaseTextElement.new(element, props, mapProps)
	local self = setmetatable({}, BaseTextElement)
	self.props = props
	self.mapProps = mapProps or Dash.identity
	self.Element = element
	self.canForceSplit = self.splitBy ~= TextSplitBy.Symbol
	self.splitBy = if self.props.SplitBy then self.props.SplitBy else TextSplitBy.Word

	self.hasRichText = self.props.EngineTags ~= nil and next(self.props.EngineTags) ~= nil
	if self.hasRichText and self.props.Text then
		self.props = Dash.assign(self.props, { Text = escape.unescapeRichFormatting(self.props.Text) })
	end

	return self
end

function BaseTextElement:_clone(p)
	return BaseTextElement.new(self.Element, p or self.props, self.mapProps)
end

local v = game:GetService("TextService")

if isCli() then
	local class = {}
	class.__index = class
	v = setmetatable({}, class)
	function class:GetTextBoundsAsync()
		return { X = 100 }
	end
end

function BaseTextElement:getWidth()
	return self:_getWidth(self.props.Text)
end

function BaseTextElement:_getWidth(text: string)
	local getTextBoundsParams = Instance.new("GetTextBoundsParams")
	getTextBoundsParams.Font = getFontFace(self.props.fontStyle)
	getTextBoundsParams.Size = self.props.fontStyle.FontSize
	getTextBoundsParams.Text = text
	if self.hasRichText then
		getTextBoundsParams.Text = getRichText(text, self.props.EngineTags) -- inferred equivalent call
		getTextBoundsParams.RichText = true
	end

	local success, result = pcall(function()
		return v:GetTextBoundsAsync(getTextBoundsParams).X
	end)

	if success then
		return result
	end

	if not set[getTextBoundsParams.Text] then
		set[getTextBoundsParams.Text] = true
		warn(`Failed to get width for the {getTextBoundsParams.Text} in BaseTextElement`)
	end

	getTextBoundsParams.RichText = false
	return v:GetTextBoundsAsync(getTextBoundsParams).X
end

function BaseTextElement:split(p: number, flag: boolean?)
	local text, v = SplitText(if self.canForceSplit and flag then TextSplitBy.Symbol else self.splitBy, function(text)
		return self:_getWidth(text)
	end, self.props.Text, p)

	return self:_clone(join(self.props, { Text = text })), if v then self:_clone(join(self.props, {
		Text = v:gsub("^%s*", ""),
	})) else nil
end

function BaseTextElement:trimStart()
	local text = self.props.Text
	if text == nil then
		return self
	end
	local text2 = text:gsub("^%s+", "")
	if text2 == "" then
		return nil
	end
	if text2 == text then
		return self
	end
	return self:_clone(join(self.props, { Text = text2 }))
end

function BaseTextElement:render(id, layoutOrder: number)
	local text = self.props.Text
	if self.hasRichText and self.props.Text and self.props.EngineTags then
		text = getRichText(self.props.Text, self.props.EngineTags) -- inferred equivalent call
	end
	return React.createElement(
		self.Element,
		self.mapProps(join(self.props, {
			id = id,
			Text = text,
			RichText = self.hasRichText,
			AutomaticSize = Enum.AutomaticSize.XY,
			LayoutOrder = layoutOrder,
			key = tostring(layoutOrder),

			EngineTags = Dash.None,
		}))
	)
end

return BaseTextElement