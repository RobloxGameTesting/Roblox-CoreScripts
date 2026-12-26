local CommonMark = script:FindFirstAncestor("CommonMark")
local AbstractBlockParser = require(CommonMark.parser.block.AbstractBlockParser)
local BlockContinue = require(CommonMark.parser.block.BlockContinue)
local DefinitionMap = require(CommonMark.node.DefinitionMap)
local InlineParser = require(CommonMark.parser.InlineParser)
local LinkReferenceDefinitionParser = require(CommonMark.internal.LinkReferenceDefinitionParser)
local Node = require(CommonMark.node.Node)
local Nodes = require(CommonMark.node.Nodes)
local ParserState = require(CommonMark.parser.block.ParserState)
local SourceLine = require(CommonMark.parser.SourceLine)
local SourceLines = require(CommonMark.parser.SourceLines)
local SourceSpan = require(CommonMark.node.SourceSpan)

local ParagraphParser = setmetatable({}, { __index = AbstractBlockParser })
ParagraphParser.__index = ParagraphParser

function ParagraphParser.new(flag: boolean?)
	return setmetatable({
		_block = Nodes.Paragraph(),
		_linkReferenceDefinitionParser = LinkReferenceDefinitionParser.new(flag),
	}, ParagraphParser)
end

function ParagraphParser:canHaveLazyContinuationLines(): boolean
	return true
end

function ParagraphParser:getBlock()
	return self._block
end

function ParagraphParser:tryContinue(object)
	if not object:isBlank() then
		return BlockContinue.atIndex(object:getIndex())
	end
	return BlockContinue.none()
end

function ParagraphParser:addLine(p)
	self._linkReferenceDefinitionParser:parse(p)
end

function ParagraphParser:addSourceSpan(p)
	self._linkReferenceDefinitionParser:addSourceSpan(p)
end

function ParagraphParser:getDefinitions()
	local linkReferenceDefinition = DefinitionMap.new("LinkReferenceDefinition")
	for _, definition in ipairs(self._linkReferenceDefinitionParser:getDefinitions()) do
		linkReferenceDefinition:putIfAbsent(definition.label, definition)
	end
	return table.freeze({ linkReferenceDefinition })
end

function ParagraphParser:closeBlock()
	for _, definition in ipairs(self._linkReferenceDefinitionParser:getDefinitions()) do
		self._block:insertBefore(definition)
	end

	if self._linkReferenceDefinitionParser:getParagraphLines():isEmpty() then
		self._block:unlink()
	else
		self._block:setSourceSpans(self._linkReferenceDefinitionParser:getParagraphSourceSpans())
	end
end

function ParagraphParser:parseInlines(object)
	local paragraphLines = self._linkReferenceDefinitionParser:getParagraphLines()
	if not paragraphLines:isEmpty() then
		object:parse(paragraphLines, self._block)
	end
end

function ParagraphParser:getParagraphLines()
	return self._linkReferenceDefinitionParser:getParagraphLines()
end

function ParagraphParser:removeLines(p: number)
	return self._linkReferenceDefinitionParser:removeLines(p)
end

return ParagraphParser