local CommonMark = script:FindFirstAncestor("CommonMark")
local AbstractBlockParser = require(CommonMark.parser.block.AbstractBlockParser)
local BlockContinue = require(CommonMark.parser.block.BlockContinue)
local BlockParserFactory = require(CommonMark.parser.block.BlockParserFactory)
local BlockStart = require(CommonMark.parser.block.BlockStart)
local Characters = require(CommonMark.text.Characters)
local MatchedBlockParser = require(CommonMark.parser.block.MatchedBlockParser)
local Node = require(CommonMark.node.Node)
local Nodes = require(CommonMark.node.Nodes)
local ParserState = require(CommonMark.parser.block.ParserState)
local Parsing = require(CommonMark.internal.util.Parsing)
local SourceLine = require(CommonMark.parser.SourceLine)

local IndentedCodeBlockParser = setmetatable({}, { __index = AbstractBlockParser })
IndentedCodeBlockParser.__index = IndentedCodeBlockParser

function IndentedCodeBlockParser.new()
	return setmetatable({
		_block = Nodes.IndentedCodeBlock(),
		_lines = {},
	}, IndentedCodeBlockParser)
end

function IndentedCodeBlockParser:getBlock()
	return self._block
end

function IndentedCodeBlockParser:tryContinue(object)
	if object:getIndent() >= Parsing.CODE_BLOCK_INDENT then
		return BlockContinue.atColumn(object:getColumn() + Parsing.CODE_BLOCK_INDENT)
	elseif object:isBlank() then
		return BlockContinue.atIndex(object:getNextNonSpaceIndex())
	end
	return BlockContinue.none()
end

function IndentedCodeBlockParser:addLine(object)
	table.insert(self._lines, object:getContent())
end

function IndentedCodeBlockParser:closeBlock()
	local lines = self._lines
	local limit = #lines - 1
	while limit >= 0 and Characters.isBlank(lines[limit + 1]) do
		limit -= 1
	end

	local list = {}
	local index = 0
	for i = 0, limit do
		index += 1
		list[index] = lines[i + 1]
		index += 1
		list[index] = "\n"
	end

	local literal = table.concat(list)
	self._block.literal = literal
end

local Factory = {}
Factory.__index = Factory

function Factory.new()
	return setmetatable({}, Factory)
end

function Factory:tryStart(object, _)
	if
		object:getIndent() >= Parsing.CODE_BLOCK_INDENT
		and not object:isBlank()
		and object:getActiveBlockParser():getBlock().kind ~= "Paragraph"
	then
		return BlockStart.of(IndentedCodeBlockParser.new()):atColumn(object:getColumn() + Parsing.CODE_BLOCK_INDENT)
	end
	return BlockStart.none()
end

IndentedCodeBlockParser.Factory = Factory

return IndentedCodeBlockParser