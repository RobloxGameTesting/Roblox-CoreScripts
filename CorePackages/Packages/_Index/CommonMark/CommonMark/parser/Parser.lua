local CommonMark = script:FindFirstAncestor("CommonMark")
local BlockParserFactory = require(CommonMark.parser.block.BlockParserFactory)
local Definitions = require(CommonMark.internal.Definitions)
local DelimiterProcessor = require(CommonMark.parser.delimiter.DelimiterProcessor)
local DocumentParser = require(CommonMark.internal.DocumentParser)
local Extension = require(CommonMark.Extension)
local IncludeSourceSpans = require(CommonMark.parser.IncludeSourceSpans)
local InlineContentParserFactory = require(CommonMark.parser.beta.InlineContentParserFactory)
local InlineParser = require(CommonMark.parser.InlineParser)
local InlineParserContext = require(CommonMark.parser.InlineParserContext)
local InlineParserContextImpl = require(CommonMark.internal.InlineParserContextImpl)
local InlineParserFactory = require(CommonMark.parser.InlineParserFactory)
local InlineParserImpl = require(CommonMark.internal.InlineParserImpl)
local LinkProcessor = require(CommonMark.parser.beta.LinkProcessor)
local Node = require(CommonMark.node.Node)
local PostProcessor = require(CommonMark.parser.PostProcessor)

local Parser = {}
Parser.__index = Parser

function Parser.new(self)
	local self2 = setmetatable({
		_blockParserFactories = DocumentParser.calculateBlockParserFactories(
			self._blockParserFactories,
			self._enabledBlockTypes
		),
		_inlineParserFactory = self:getInlineParserFactory(),
		_postProcessors = self._postProcessors,
		_inlineContentParserFactories = self._inlineContentParserFactories,
		_delimiterProcessors = self._delimiterProcessors,
		_linkProcessors = self._linkProcessors,
		_linkMarkers = self._linkMarkers,
		_includeSourceSpans = self._includeSourceSpans,
		_maxOpenBlockParsers = self._maxOpenBlockParsers,
		_maxInlineNesting = self._maxInlineNesting,
		_enabledInlineTypes = self._enabledInlineTypes,
		_linkReferenceDefinitions = self._linkReferenceDefinitions,
	}, Parser)

	local inlineParserContextImpl = InlineParserContextImpl.new(
		self2._inlineContentParserFactories,
		self2._delimiterProcessors,
		self2._linkProcessors,
		self2._linkMarkers,
		self2._maxInlineNesting,
		Definitions.new(),
		self2._enabledInlineTypes
	)
	self2._inlineParserFactory:create(inlineParserContextImpl)
	return self2
end

local Builder = {}
Builder.__index = Builder

function Parser.builder()
	return Builder.new()
end

function Parser:parse(p: string)
	local documentParser = self:createDocumentParser()
	local parsed = documentParser:parse(p)
	return self:postProcess(parsed)
end

function Parser:parseReader(p: string)
	local documentParser = self:createDocumentParser()
	local reader = documentParser:parseReader(p)
	return self:postProcess(reader)
end

function Parser:createDocumentParser()
	return DocumentParser.new(
		self._blockParserFactories,
		self._inlineParserFactory,
		self._inlineContentParserFactories,
		self._delimiterProcessors,
		self._linkProcessors,
		self._linkMarkers,
		self._includeSourceSpans,
		self._maxOpenBlockParsers,
		self._maxInlineNesting,
		self._enabledInlineTypes,
		self._linkReferenceDefinitions
	)
end

function Parser:postProcess(p)
	for _, postProcessor in ipairs(self._postProcessors) do
		p = postProcessor:process(p)
	end
	return p
end

function Builder.new()
	return setmetatable({
		_blockParserFactories = {},
		_inlineContentParserFactories = {},
		_delimiterProcessors = {},
		_linkProcessors = {},
		_postProcessors = {},
		_linkMarkers = {},
		_enabledBlockTypes = DocumentParser.getDefaultBlockParserTypes(),
		_enabledInlineTypes = nil,
		_linkReferenceDefinitions = true,
		_inlineParserFactory = nil,
		_includeSourceSpans = IncludeSourceSpans.NONE,
		_maxOpenBlockParsers = 100,
		_maxInlineNesting = 100,
	}, Builder)
end

function Builder.build(object)
	return Parser.new(object)
end

function Builder.extensions(p, list)
	for _, item in ipairs(list) do
		local extendParser = item.extendParser
		if extendParser ~= nil then
			extendParser(p)
		end
	end
	return p
end

function Builder:enabledBlockTypes(enabledBlockTypes)
	DocumentParser.checkEnabledBlockTypes(enabledBlockTypes)
	self._enabledBlockTypes = enabledBlockTypes
	return self
end

function Builder:enabledInlineTypes(enabledInlineTypes)
	if enabledInlineTypes ~= nil then
		InlineParserImpl.checkEnabledInlineTypes(enabledInlineTypes)
	end
	self._enabledInlineTypes = enabledInlineTypes
	return self
end

function Builder:linkReferenceDefinitions(linkReferenceDefinitions: boolean)
	self._linkReferenceDefinitions = linkReferenceDefinitions
	return self
end

function Builder:includeSourceSpans(includeSourceSpans)
	self._includeSourceSpans = includeSourceSpans
	return self
end

function Builder:maxOpenBlockParsers(maxOpenBlockParsers: number)
	if maxOpenBlockParsers < 0 then
		error("maxOpenBlockParsers must be >= 0")
	end
	self._maxOpenBlockParsers = maxOpenBlockParsers
	return self
end

function Builder:maxInlineNesting(maxInlineNesting: number)
	if maxInlineNesting < 0 then
		error("maxInlineNesting must be >= 0")
	end
	self._maxInlineNesting = maxInlineNesting
	return self
end

function Builder:customBlockParserFactory(blockParserFactory)
	table.insert(self._blockParserFactories, blockParserFactory)
	return self
end

function Builder:customInlineContentParserFactory(inlineContentParserFactory)
	table.insert(self._inlineContentParserFactories, inlineContentParserFactory)
	return self
end

function Builder:customDelimiterProcessor(delimiterProcessor)
	table.insert(self._delimiterProcessors, delimiterProcessor)
	return self
end

function Builder:linkProcessor(linkProcessor)
	table.insert(self._linkProcessors, linkProcessor)
	return self
end

function Builder:linkMarker(key: number)
	self._linkMarkers[key] = true
	return self
end

function Builder:postProcessor(postProcessor)
	table.insert(self._postProcessors, postProcessor)
	return self
end

function Builder:inlineParserFactory(inlineParserFactory)
	self._inlineParserFactory = inlineParserFactory
	return self
end

local functions = {
	create = function(self, inlineParserContextImpl)
		return (InlineParserImpl.new(inlineParserContextImpl))
	end,
}

function Builder:getInlineParserFactory()
	local inlineParserFactory = self._inlineParserFactory
	if inlineParserFactory ~= nil then
		return inlineParserFactory
	end
	return functions
end

Parser.Builder = Builder

return Parser