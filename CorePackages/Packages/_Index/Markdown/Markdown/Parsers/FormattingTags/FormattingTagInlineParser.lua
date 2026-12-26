local Markdown = script:FindFirstAncestor("Markdown")
local parent = Markdown.Parent
local CommonMark = require(parent.CommonMark)
local FormattingTag = require(script.Parent.FormattingTag)

local set = {
	[98] = true,
	[105] = true,
	[117] = true,
	[115] = true,
}

local FormattingTagInlineParser = {}
FormattingTagInlineParser.__index = FormattingTagInlineParser

function FormattingTagInlineParser.new()
	return setmetatable({}, FormattingTagInlineParser)
end

function FormattingTagInlineParser:tryParse(object)
	local scanner = object:scanner()
	local position = scanner:position()
	scanner:next()
	scanner:nextChar(47)
	if not set[scanner:peek()] then
		return CommonMark.Parser.Beta.ParsedInline.none()
	end
	scanner:next()
	if not scanner:nextChar(62) then
		return CommonMark.Parser.Beta.ParsedInline.none()
	end
	local content = scanner:getSource(position, scanner:position()):getContent()
	return CommonMark.Parser.Beta.ParsedInline.of(FormattingTag.text(content), scanner:position())
end

local Factory = {}
Factory.__index = Factory

function Factory.new()
	return setmetatable({}, Factory)
end

function Factory:getTriggerCharacters()
	return { [60] = true }
end

function Factory.create(_)
	return FormattingTagInlineParser.new()
end

FormattingTagInlineParser.Factory = Factory

return FormattingTagInlineParser