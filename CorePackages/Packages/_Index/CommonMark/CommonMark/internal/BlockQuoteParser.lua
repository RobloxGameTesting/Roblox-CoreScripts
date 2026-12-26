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

local byte = string.byte

local BlockQuoteParser = setmetatable({}, { __index = AbstractBlockParser })
BlockQuoteParser.__index = BlockQuoteParser

function BlockQuoteParser.new()
	return setmetatable({ _block = Nodes.BlockQuote() }, BlockQuoteParser)
end

local function isMarker(object, nextNonSpaceIndex: number): boolean -- 2 equivalent calls inferred from this helper
	local content = object:getLine():getContent()
	return object:getIndent() < Parsing.CODE_BLOCK_INDENT
		and nextNonSpaceIndex < #content
		and byte(content, nextNonSpaceIndex + 1) == 62
end

function BlockQuoteParser:isContainer(): boolean
	return true
end

function BlockQuoteParser:canContain(_): boolean
	return true
end

function BlockQuoteParser:getBlock()
	return self._block
end

function BlockQuoteParser:tryContinue(object)
	local nextNonSpaceIndex = object:getNextNonSpaceIndex()
	if isMarker(object, nextNonSpaceIndex) then -- inferred equivalent call
		local v = object:getColumn() + object:getIndent() + 1

		if Characters.isSpaceOrTab(object:getLine():getContent(), nextNonSpaceIndex + 1) then
			v += 1
		end
		return BlockContinue.atColumn(v)
	end
	return BlockContinue.none()
end

local Factory = {}
Factory.__index = Factory

function Factory.new()
	return setmetatable({}, Factory)
end

function Factory:tryStart(object, _)
	local nextNonSpaceIndex = object:getNextNonSpaceIndex()
	if isMarker(object, nextNonSpaceIndex) then -- inferred equivalent call
		local v = object:getColumn() + object:getIndent() + 1

		if Characters.isSpaceOrTab(object:getLine():getContent(), nextNonSpaceIndex + 1) then
			v += 1
		end
		return BlockStart.of(BlockQuoteParser.new()):atColumn(v)
	end
	return BlockStart.none()
end

BlockQuoteParser.Factory = Factory

return BlockQuoteParser