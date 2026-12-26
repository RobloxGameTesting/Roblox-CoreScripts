local Markdown = script:FindFirstAncestor("Markdown")
local parent = Markdown.Parent
local CommonMark = require(parent.CommonMark)
local Mention = require(script.Parent.Mention)

local result = CommonMark.Text.AsciiMatcher.builder():range(48, 57):build()
local result2 = CommonMark.Text.AsciiMatcher.builder()
	:range(65, 90)
	:range(97, 122)
	:range(48, 57)
	:c(95)
	:build()

local MentionInlineParser = {}
MentionInlineParser.__index = MentionInlineParser

function MentionInlineParser.new()
	return setmetatable({}, MentionInlineParser)
end

function MentionInlineParser:tryParse(object)
	local scanner = object:scanner()
	scanner:next()
	if not scanner:nextChar(64) then
		return CommonMark.Parser.Beta.ParsedInline.none()
	end

	local position = scanner:position()
	if scanner:match(result) == 0 then
		return CommonMark.Parser.Beta.ParsedInline.none()
	end
	local content = scanner:getSource(position, scanner:position()):getContent()

	local content2
	if scanner:nextChar(58) then
		local position2 = scanner:position()
		if scanner:match(result2) == 0 then
			return CommonMark.Parser.Beta.ParsedInline.none()
		end
		content2 = scanner:getSource(position2, scanner:position()):getContent()
	end

	if not scanner:nextChar(62) then
		return CommonMark.Parser.Beta.ParsedInline.none()
	end
	return CommonMark.Parser.Beta.ParsedInline.of(Mention(content, content2), scanner:position())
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
	return MentionInlineParser.new()
end

MentionInlineParser.Factory = Factory

return MentionInlineParser