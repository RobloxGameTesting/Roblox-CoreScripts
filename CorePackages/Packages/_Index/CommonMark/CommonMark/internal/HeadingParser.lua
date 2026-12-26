local CommonMark = script:FindFirstAncestor("CommonMark")
local AbstractBlockParser = require(CommonMark.parser.block.AbstractBlockParser)
local BlockContinue = require(CommonMark.parser.block.BlockContinue)
local BlockParserFactory = require(CommonMark.parser.block.BlockParserFactory)
local BlockStart = require(CommonMark.parser.block.BlockStart)
local Characters = require(CommonMark.text.Characters)
local InlineParser = require(CommonMark.parser.InlineParser)
local MatchedBlockParser = require(CommonMark.parser.block.MatchedBlockParser)
local Node = require(CommonMark.node.Node)
local Nodes = require(CommonMark.node.Nodes)
local ParserState = require(CommonMark.parser.block.ParserState)
local Parsing = require(CommonMark.internal.util.Parsing)
local Scanner = require(CommonMark.parser.beta.Scanner)
local SourceLine = require(CommonMark.parser.SourceLine)
local SourceLines = require(CommonMark.parser.SourceLines)

local byte = string.byte

local HeadingParser = setmetatable({}, { __index = AbstractBlockParser })
HeadingParser.__index = HeadingParser

function HeadingParser.new(level: number, content)
	local block = Nodes.Heading()
	block.level = level
	return setmetatable({
		_block = block,
		_content = content,
	}, HeadingParser)
end

function HeadingParser:getBlock()
	return self._block
end

function HeadingParser:tryContinue(_)
	return BlockContinue.none()
end

function HeadingParser:parseInlines(object)
	object:parse(self._content, self._block)
end

local function getAtxHeading(substring)
	local result = Scanner.of(SourceLines.of(substring))
	local level = result:matchMultiple(35)

	if level == 0 or level > 6 then
		return nil
	end

	if not result:hasNext() then
		return HeadingParser.new(level, SourceLines.empty())
	end

	local result2 = result:peek()
	if result2 ~= 32 and result2 ~= 9 then
		return nil
	end

	result:whitespace()
	local position = result:position()
	local position2 = position
	local flag = true

	while result:hasNext() do
		local result3 = result:peek()
		if result3 == 35 then
			if flag then
				result:matchMultiple(35)
				local whitespace = result:whitespace()

				if result:hasNext() then
					position2 = result:position()
				end
				flag = whitespace > 0
			else
				result:next()
				position2 = result:position()
			end
		elseif result3 == 32 or result3 == 9 then
			flag = true
			result:next()
		else
			flag = false
			result:next()
			position2 = result:position()
		end
	end

	local source = result:getSource(position, position2)
	local content = source:getContent()
	if content == "" then
		return HeadingParser.new(level, SourceLines.empty())
	end
	return HeadingParser.new(level, source)
end

local function isSetextHeadingRest(content: string, p: number, p2: number): boolean -- 2 equivalent calls inferred from this helper
	local skip = Characters.skip(p2, content, p, #content)
	local skipSpaceTab = Characters.skipSpaceTab(content, skip, #content)
	return skipSpaceTab >= #content
end

local function getSetextHeadingLevel(content: string, nextNonSpaceIndex: number): number -- 1 equivalent call inferred from this helper
	local byte2 = byte(content, nextNonSpaceIndex + 1)
	if byte2 == 61 then
		if isSetextHeadingRest(content, nextNonSpaceIndex + 1, 61) then -- inferred equivalent call
			return 1
		end
	elseif byte2 == 45 and isSetextHeadingRest(content, nextNonSpaceIndex + 1, 45) then -- inferred equivalent call
		return 2
	end

	return 0
end

local Factory = {}
Factory.__index = Factory

function Factory.new()
	return setmetatable({}, Factory)
end

function Factory:tryStart(object, object2)
	if object:getIndent() >= Parsing.CODE_BLOCK_INDENT then
		return BlockStart.none()
	end

	local line = object:getLine()
	local nextNonSpaceIndex = object:getNextNonSpaceIndex()

	if byte(line:getContent(), nextNonSpaceIndex + 1) == 35 then
		local atxHeading = getAtxHeading(line:substring(nextNonSpaceIndex, #line:getContent()))
		if atxHeading ~= nil then
			return BlockStart.of(atxHeading):atIndex(#line:getContent())
		end
	end

	local setextHeadingLevel = getSetextHeadingLevel(line:getContent(), nextNonSpaceIndex) -- inferred equivalent call
	if setextHeadingLevel > 0 then
		local paragraphLines = object2:getParagraphLines()
		if not paragraphLines:isEmpty() then
			return BlockStart.of(HeadingParser.new(setextHeadingLevel, paragraphLines))
				:atIndex(#line:getContent())
				:replaceParagraphLines(#paragraphLines:getLines())
		end
	end

	return BlockStart.none()
end

HeadingParser.Factory = Factory

return HeadingParser