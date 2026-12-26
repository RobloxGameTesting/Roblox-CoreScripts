local CommonMark = script:FindFirstAncestor("CommonMark")
local Escaping = require(CommonMark.internal.util.Escaping)
local InlineContentParser = require(CommonMark.parser.beta.InlineContentParser)
local InlineContentParserFactory = require(CommonMark.parser.beta.InlineContentParserFactory)
local InlineParserState = require(CommonMark.parser.beta.InlineParserState)
local Nodes = require(CommonMark.node.Nodes)
local ParsedInline = require(CommonMark.parser.beta.ParsedInline)

local char, find = string.char, string.find

local BackslashInlineParser = {}
BackslashInlineParser.__index = BackslashInlineParser

local pattern = "^" .. Escaping.ESCAPABLE .. "$"

function BackslashInlineParser.new(hardLineBreakEnabled: boolean?)
	return setmetatable({ _hardLineBreakEnabled = hardLineBreakEnabled ~= false }, BackslashInlineParser)
end

function BackslashInlineParser:tryParse(object)
	local scanner = object:scanner()

	scanner:next()

	local result = scanner:peek()
	if result == 10 and self._hardLineBreakEnabled then
		scanner:next()
		return ParsedInline.of(Nodes.HardLineBreak(), scanner:position())
	elseif find(char(result), pattern) ~= nil then
		scanner:next()
		return ParsedInline.of(Nodes.Text((char(result))), scanner:position())
	end
	return ParsedInline.of(Nodes.Text("\\"), scanner:position())
end

local Factory = {}
Factory.__index = Factory

function Factory.new(hardLineBreakEnabled: boolean?)
	return setmetatable({ _hardLineBreakEnabled = hardLineBreakEnabled }, Factory)
end

function Factory:getTriggerCharacters()
	return { [92] = true }
end

function Factory.create(self)
	return BackslashInlineParser.new(self._hardLineBreakEnabled)
end

BackslashInlineParser.Factory = Factory

return BackslashInlineParser