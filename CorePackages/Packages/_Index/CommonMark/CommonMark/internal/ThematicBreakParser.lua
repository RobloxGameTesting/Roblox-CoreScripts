local CommonMark = script:FindFirstAncestor("CommonMark")
local AbstractBlockParser = require(CommonMark.parser.block.AbstractBlockParser)
local BlockContinue = require(CommonMark.parser.block.BlockContinue)
local BlockParserFactory = require(CommonMark.parser.block.BlockParserFactory)
local BlockStart = require(CommonMark.parser.block.BlockStart)
local MatchedBlockParser = require(CommonMark.parser.block.MatchedBlockParser)
local Nodes = require(CommonMark.node.Nodes)
local ParserState = require(CommonMark.parser.block.ParserState)

local byte, sub = string.byte, string.sub

local ThematicBreakParser = setmetatable({}, { __index = AbstractBlockParser })
ThematicBreakParser.__index = ThematicBreakParser

function ThematicBreakParser.new(literal: string)
	local block = Nodes.ThematicBreak()
	block.literal = literal
	return setmetatable({ _block = block }, ThematicBreakParser)
end

function ThematicBreakParser:getBlock()
	return self._block
end

function ThematicBreakParser:tryContinue(_)
	return BlockContinue.none()
end

local function isThematicBreak(content: string, nextNonSpaceIndex: number): boolean
	local count = 0
	local count2 = 0
	local count3 = 0
	for i = nextNonSpaceIndex, #content - 1 do
		local byte2 = byte(content, i + 1)
		if byte2 == 45 then
			count += 1
		elseif byte2 == 95 then
			count2 += 1
		elseif byte2 == 42 then
			count3 += 1
		elseif byte2 ~= 32 and byte2 ~= 9 then
			return false
		end
	end

	return count >= 3 and count2 == 0 and count3 == 0
		or count2 >= 3 and count == 0 and count3 == 0
		or count3 >= 3 and count == 0 and count2 == 0
end

local Factory = {}
Factory.__index = Factory

function Factory.new()
	return setmetatable({}, Factory)
end

function Factory:tryStart(object, _)
	if object:getIndent() >= 4 then
		return BlockStart.none()
	end
	local nextNonSpaceIndex = object:getNextNonSpaceIndex()
	local content = object:getLine():getContent()
	if isThematicBreak(content, nextNonSpaceIndex) then
		local literal = sub(content, object:getIndex() + 1, #content)
		return BlockStart.of(ThematicBreakParser.new(literal)):atIndex(#content)
	end
	return BlockStart.none()
end

ThematicBreakParser.Factory = Factory

return ThematicBreakParser