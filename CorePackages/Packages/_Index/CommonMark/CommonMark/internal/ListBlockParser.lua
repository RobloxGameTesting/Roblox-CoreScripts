local CommonMark = script:FindFirstAncestor("CommonMark")
local AbstractBlockParser = require(CommonMark.parser.block.AbstractBlockParser)
local BlockContinue = require(CommonMark.parser.block.BlockContinue)
local BlockParserFactory = require(CommonMark.parser.block.BlockParserFactory)
local BlockStart = require(CommonMark.parser.block.BlockStart)
local ListItemParser = require(CommonMark.internal.ListItemParser)
local MatchedBlockParser = require(CommonMark.parser.block.MatchedBlockParser)
local Node = require(CommonMark.node.Node)
local Nodes = require(CommonMark.node.Nodes)
local ParserState = require(CommonMark.parser.block.ParserState)
local Parsing = require(CommonMark.internal.util.Parsing)

local byte, char, sub = string.byte, string.char, string.sub

local ListBlockParser = setmetatable({}, { __index = AbstractBlockParser })
ListBlockParser.__index = ListBlockParser

function ListBlockParser.new(block)
	return setmetatable({
		_block = block,
		_hadBlankLine = false,
		_linesAfterBlank = 0,
	}, ListBlockParser)
end

function ListBlockParser:isContainer(): boolean
	return true
end

function ListBlockParser:canContain(p): boolean
	if p.kind == "ListItem" then
		if self._hadBlankLine and self._linesAfterBlank == 1 then
			self._block.tight = false
			self._hadBlankLine = false
		end
		return true
	end
	return false
end

function ListBlockParser:getBlock()
	return self._block
end

function ListBlockParser:tryContinue(object)
	if object:isBlank() then
		self._hadBlankLine = true
		self._linesAfterBlank = 0
	elseif self._hadBlankLine then
		self._linesAfterBlank += 1
	end

	return BlockContinue.atIndex(object:getIndex())
end

local class = {}
class.__index = class

function class.new(listBlock, contentColumn: number)
	return setmetatable({
		listBlock = listBlock,
		contentColumn = contentColumn,
	}, class)
end

local class2 = {}
class2.__index = class2

function class2.new(listBlock, indexAfterMarker: number)
	return setmetatable({
		listBlock = listBlock,
		indexAfterMarker = indexAfterMarker,
	}, class2)
end

local function isSpaceTabOrEnd(text: string, p: number): boolean -- 2 equivalent calls inferred from this helper
	if p < #text then
		local byte2 = byte(text, p + 1)
		return byte2 == 32 or byte2 == 9
	end

	return true
end

local function parseOrderedList(text: string, start: number)
	local count = 0
	for i = start, #text - 1 do
		local byte2 = byte(text, i + 1)

		if byte2 >= 48 and byte2 <= 57 then
			count += 1
			if count > 9 then
				return nil
			end
		elseif byte2 == 46 or byte2 == 41 then
			if count >= 1 and isSpaceTabOrEnd(text, i + 1) then -- inferred equivalent call
				local markerStartNumber = sub(text, start + 1, i)
				local listBlock = Nodes.OrderedList()

				listBlock.markerStartNumber = tonumber(markerStartNumber)
				listBlock.markerDelimiter = char(byte2)
				return class2.new(listBlock, i + 1)
			end
			return nil
		else
			return nil
		end
	end
	return nil
end

local function parseListMarker(content: string, nextNonSpaceIndex: number)
	local byte2 = byte(content, nextNonSpaceIndex + 1)

	if byte2 == 45 or byte2 == 43 or byte2 == 42 then
		if isSpaceTabOrEnd(content, nextNonSpaceIndex + 1) then -- inferred equivalent call
			local listBlock = Nodes.BulletList()
			listBlock.marker = char(byte2)
			return class2.new(listBlock, nextNonSpaceIndex + 1)
		end
		return nil
	end

	return parseOrderedList(content, nextNonSpaceIndex)
end

local function parseList(content: string, nextNonSpaceIndex: number, p: number, flag: boolean)
	local listMarker = parseListMarker(content, nextNonSpaceIndex)
	if listMarker == nil then
		return nil
	end
	local listBlock = listMarker.listBlock

	local indexAfterMarker = listMarker.indexAfterMarker
	local sum = p + (indexAfterMarker - nextNonSpaceIndex)

	local v = sum

	local found = false
	for i = indexAfterMarker, #content - 1 do
		local byte2 = byte(content, i + 1)
		if byte2 == 9 then
			v += Parsing.columnsToNextTabStop(v)
		elseif byte2 == 32 then
			v += 1
		else
			found = true
			break
		end
	end

	if flag then
		if listBlock.kind == "OrderedList" and listBlock.markerStartNumber ~= 1 then
			return nil
		end

		if not found then
			return nil
		end
	end

	if not found or v - sum > Parsing.CODE_BLOCK_INDENT then
		v = sum + 1
	end

	return class.new(listBlock, v)
end

local function listsMatch(block, listBlock): boolean -- 1 equivalent call inferred from this helper
	if block.kind == "BulletList" and listBlock.kind == "BulletList" then
		return block.marker == listBlock.marker
	elseif block.kind == "OrderedList" and listBlock.kind == "OrderedList" then
		return block.markerDelimiter == listBlock.markerDelimiter
	end
	return false
end

local Factory = {}
Factory.__index = Factory

function Factory.new()
	return setmetatable({}, Factory)
end

function Factory:tryStart(object, object2)
	local matchedBlockParser = object2:getMatchedBlockParser()

	if object:getIndent() >= Parsing.CODE_BLOCK_INDENT then
		return BlockStart.none()
	end
	local nextNonSpaceIndex = object:getNextNonSpaceIndex()
	local sum = object:getColumn() + object:getIndent()
	local flag = not object2:getParagraphLines():isEmpty()
	local list = parseList(object:getLine():getContent(), nextNonSpaceIndex, sum, flag)
	if list == nil then
		return BlockStart.none()
	end

	local contentColumn = list.contentColumn
	local listItemParser = ListItemParser.new(object:getIndent(), contentColumn - object:getColumn())

	if
		getmetatable(matchedBlockParser) ~= ListBlockParser
		or not listsMatch(matchedBlockParser:getBlock(), list.listBlock) -- inferred equivalent call
	then
		local listBlockParser = ListBlockParser.new(list.listBlock)

		list.listBlock.tight = true

		return BlockStart.of(listBlockParser, listItemParser):atColumn(contentColumn)
	end
	return BlockStart.of(listItemParser):atColumn(contentColumn)
end

ListBlockParser.Factory = Factory

return ListBlockParser