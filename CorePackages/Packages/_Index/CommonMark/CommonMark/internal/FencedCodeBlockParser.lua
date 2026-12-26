local CommonMark = script:FindFirstAncestor("CommonMark")
local AbstractBlockParser = require(CommonMark.parser.block.AbstractBlockParser)
local BlockContinue = require(CommonMark.parser.block.BlockContinue)
local BlockParserFactory = require(CommonMark.parser.block.BlockParserFactory)
local BlockStart = require(CommonMark.parser.block.BlockStart)
local Characters = require(CommonMark.text.Characters)
local Escaping = require(CommonMark.internal.util.Escaping)
local MatchedBlockParser = require(CommonMark.parser.block.MatchedBlockParser)
local Nodes = require(CommonMark.node.Nodes)
local ParserState = require(CommonMark.parser.block.ParserState)
local Parsing = require(CommonMark.internal.util.Parsing)
local SourceLine = require(CommonMark.parser.SourceLine)

local byte, char, sub = string.byte, string.char, string.sub

local unescapeString = Escaping.unescapeString

local FencedCodeBlockParser = setmetatable({}, { __index = AbstractBlockParser })
FencedCodeBlockParser.__index = FencedCodeBlockParser

function FencedCodeBlockParser.new(fenceChar: number, openingFenceLength: number, fenceIndent: number)
	local block = Nodes.FencedCodeBlock()
	block.fenceCharacter = char(fenceChar)
	block:setOpeningFenceLength(openingFenceLength)
	block.fenceIndent = fenceIndent
	return setmetatable({
		_block = block,
		_fenceChar = fenceChar,
		_openingFenceLength = openingFenceLength,
		_firstLine = nil,
		_otherLines = {},
	}, FencedCodeBlockParser)
end

function FencedCodeBlockParser:getBlock()
	return self._block
end

function FencedCodeBlockParser:tryContinue(object)
	local nextNonSpaceIndex = object:getNextNonSpaceIndex()
	local index = object:getIndex()
	local content = object:getLine():getContent()

	if
		object:getIndent() < Parsing.CODE_BLOCK_INDENT
		and nextNonSpaceIndex < #content
		and self:tryClosing(content, nextNonSpaceIndex)
	then
		return BlockContinue.finished()
	end

	local fenceIndent = self._block.fenceIndent
	local len = #content
	while fenceIndent > 0 and index < len and byte(content, index + 1) == 32 do
		index += 1
		fenceIndent -= 1
	end

	return BlockContinue.atIndex(index)
end

function FencedCodeBlockParser:addLine(object)
	if self._firstLine == nil then
		self._firstLine = object:getContent()
	else
		table.insert(self._otherLines, object:getContent())
		table.insert(self._otherLines, "\n")
	end
end

local function trim(firstLine: string): string
	local count = 0
	local count2 = #firstLine
	while count < count2 and byte(firstLine, count + 1) <= 32 do
		count += 1
	end
	while count < count2 and byte(firstLine, count2 - 1 + 1) <= 32 do
		count2 -= 1
	end
	return (sub(firstLine, count + 1, count2))
end

function FencedCodeBlockParser:closeBlock()
	self._block.info = unescapeString(trim(self._firstLine))
	self._block.literal = table.concat(self._otherLines)
end

local function checkOpener(content: string, nextNonSpaceIndex: number, indent: number)
	local count = 0
	local count2 = 0
	for i = nextNonSpaceIndex, #content - 1 do
		local byte2 = byte(content, i + 1)
		if byte2 == 96 then
			count += 1
		elseif byte2 == 126 then
			count2 += 1
		else
			break
		end
	end

	if count >= 3 and count2 == 0 then
		if Characters.find(96, content, nextNonSpaceIndex + count) ~= -1 then
			return nil
		end
		return FencedCodeBlockParser.new(96, count, indent)
	elseif count2 >= 3 and count == 0 then
		return FencedCodeBlockParser.new(126, count2, indent)
	end
	return nil
end

local Factory = {}
Factory.__index = Factory

function Factory.new()
	return setmetatable({}, Factory)
end

function Factory:tryStart(object, _)
	local indent = object:getIndent()
	if indent >= Parsing.CODE_BLOCK_INDENT then
		return BlockStart.none()
	end

	local nextNonSpaceIndex = object:getNextNonSpaceIndex()
	local result = checkOpener(object:getLine():getContent(), nextNonSpaceIndex, indent)
	if result ~= nil then
		return BlockStart.of(result):atIndex(nextNonSpaceIndex + result._block:getOpeningFenceLength())
	end

	return BlockStart.none()
end

FencedCodeBlockParser.Factory = Factory

function FencedCodeBlockParser:tryClosing(content: string, nextNonSpaceIndex: number): boolean
	local closingFenceLength = Characters.skip(self._fenceChar, content, nextNonSpaceIndex, #content)
		- nextNonSpaceIndex
	if closingFenceLength < self._openingFenceLength then
		return false
	end

	local skipSpaceTab = Characters.skipSpaceTab(content, nextNonSpaceIndex + closingFenceLength, #content)
	if skipSpaceTab == #content then
		self._block:setClosingFenceLength(closingFenceLength)
		return true
	end
	return false
end

return FencedCodeBlockParser