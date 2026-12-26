local CommonMark = script:FindFirstAncestor("CommonMark")
local AutolinkInlineParser = require(CommonMark.internal.inline.AutolinkInlineParser)
local BackslashInlineParser = require(CommonMark.internal.inline.BackslashInlineParser)
local BackticksInlineParser = require(CommonMark.internal.inline.BackticksInlineParser)
local Bracket = require(CommonMark.internal.Bracket)
local Characters = require(CommonMark.text.Characters)
local CoreLinkProcessor = require(CommonMark.internal.inline.CoreLinkProcessor)
local Delimiter = require(CommonMark.internal.Delimiter)
local DelimiterProcessor = require(CommonMark.parser.delimiter.DelimiterProcessor)
local EmphasisDelimiterProcessor = require(CommonMark.internal.inline.EmphasisDelimiterProcessor)
local EntityInlineParser = require(CommonMark.internal.inline.EntityInlineParser)
local Escaping = require(CommonMark.internal.util.Escaping)
local HtmlInlineParser = require(CommonMark.internal.inline.HtmlInlineParser)
local InlineContentParser = require(CommonMark.parser.beta.InlineContentParser)
local InlineContentParserFactory = require(CommonMark.parser.beta.InlineContentParserFactory)
local InlineParserContext = require(CommonMark.parser.InlineParserContext)
local Integer = require(CommonMark.internal.port.Integer)
local LinkInfo = require(CommonMark.parser.beta.LinkInfo)
local LinkProcessor = require(CommonMark.parser.beta.LinkProcessor)
local LinkResult = require(CommonMark.parser.beta.LinkResult)
local LinkScanner = require(CommonMark.internal.util.LinkScanner)
local Node = require(CommonMark.node.Node)
local Nodes = require(CommonMark.node.Nodes)
local Position = require(CommonMark.parser.beta.Position)
local Scanner = require(CommonMark.parser.beta.Scanner)
local SourceLines = require(CommonMark.parser.SourceLines)
local SourceSpans = require(CommonMark.node.SourceSpans)
local StaggeredDelimiterProcessor = require(CommonMark.internal.StaggeredDelimiterProcessor)

local gsub, sub = string.gsub, string.sub

local END = Scanner.END

local InlineParserImpl = {}
InlineParserImpl.__index = InlineParserImpl

local defaultInlineTypes = table.freeze({
	"Code",
	"HtmlInline",
	"Autolink",
	"Entity",
	"BackslashEscape",
	"Emphasis",
	"Link",
	"Image",
	"HardLineBreak",
})

local defaultInlineTypeSet = {}
for _, defaultInlineType in ipairs(defaultInlineTypes) do
	defaultInlineTypeSet[defaultInlineType] = true
end
table.freeze(defaultInlineTypeSet)

function InlineParserImpl.getDefaultInlineTypes()
	return defaultInlineTypes
end

function InlineParserImpl.checkEnabledInlineTypes(enabledInlineTypes)
	for _, enabledInlineType in ipairs(enabledInlineTypes) do
		if not defaultInlineTypeSet[enabledInlineType] then
			local text = table.concat(defaultInlineTypes, ", ")
			error(`Can't enable inline type {enabledInlineType}, possible options are: [{text}]`)
		end
	end
end

local function calculateEnabledInlineTypes(context)
	local getEnabledInlineTypes = context.getEnabledInlineTypes
	local enabledInlineTypes = if getEnabledInlineTypes ~= nil then getEnabledInlineTypes(context) else nil
	if enabledInlineTypes == nil then
		return defaultInlineTypeSet
	end
	InlineParserImpl.checkEnabledInlineTypes(enabledInlineTypes)
	local enabledInlineTypeSet = {}
	for _, enabledInlineType in ipairs(enabledInlineTypes) do
		enabledInlineTypeSet[enabledInlineType] = true
	end
	return enabledInlineTypeSet
end

local function addDelimiterProcessorForChar(key: number, item, dict) -- 3 equivalent calls inferred from this helper
	local entry = dict[key]
	dict[key] = item
	if entry ~= nil then
		error(`Delimiter processor conflict with delimiter char '{string.char(key)}'`)
	end
end

local function addDelimiterProcessors(list, delimiterProcessors)
	for _, item in ipairs(list) do
		local openingCharacter = item:getOpeningCharacter()
		local closingCharacter = item:getClosingCharacter()
		if openingCharacter == closingCharacter then
			local delimiterProcessor = delimiterProcessors[openingCharacter]
			if
				delimiterProcessor ~= nil
				and delimiterProcessor:getOpeningCharacter() == delimiterProcessor:getClosingCharacter()
			then
				local delimiterProcessor2

				if getmetatable(delimiterProcessor) == StaggeredDelimiterProcessor then
					delimiterProcessor2 = delimiterProcessor
				else
					delimiterProcessor2 = StaggeredDelimiterProcessor.new(openingCharacter)
					delimiterProcessor2:add(delimiterProcessor)
				end
				delimiterProcessor2:add(item)
				delimiterProcessors[openingCharacter] = delimiterProcessor2
			else
				addDelimiterProcessorForChar(openingCharacter, item, delimiterProcessors) -- inferred equivalent call
			end
		else
			addDelimiterProcessorForChar(openingCharacter, item, delimiterProcessors) -- inferred equivalent call
			addDelimiterProcessorForChar(closingCharacter, item, delimiterProcessors) -- inferred equivalent call
		end
	end
end

local function calculateDelimiterProcessors(customDelimiterProcessors, enabledInlineTypes)
	local delimiterProcessors = {}

	if enabledInlineTypes.Emphasis then
		addDelimiterProcessors(
			{ EmphasisDelimiterProcessor.new(42), EmphasisDelimiterProcessor.new(95) },
			delimiterProcessors
		)
	end
	addDelimiterProcessors(customDelimiterProcessors, delimiterProcessors)
	return delimiterProcessors
end

local function calculateLinkMarkers(customLinkMarkers, enabledInlineTypes) -- 1 equivalent call inferred from this helper
	local linkMarkers = {}
	for k in pairs(customLinkMarkers) do
		linkMarkers[k] = true
	end
	if enabledInlineTypes.Image then
		linkMarkers[33] = true
	end
	return linkMarkers
end

local function calculateSpecialCharacters(
	linkMarkers,
	delimiterProcessors,
	inlineContentParserFactories,
	bracketsEnabled: boolean
)
	local clone = table.clone(linkMarkers)
	for k in pairs(delimiterProcessors) do
		clone[k] = true
	end
	for _, inlineContentParserFactory in ipairs(inlineContentParserFactories) do
		for k in pairs(inlineContentParserFactory:getTriggerCharacters()) do
			clone[k] = true
		end
	end
	if bracketsEnabled then
		clone[91] = true
		clone[93] = true
	end
	clone[33] = true
	clone[10] = true
	return clone
end

function InlineParserImpl.new(context)
	local self = setmetatable({ _nestingDepths = {}, _delimiterIndexes = {}, _disallowWalked = {} }, InlineParserImpl)
	self._context = context
	local enabledInlineTypes = calculateEnabledInlineTypes(context)
	self._enabledInlineTypes = enabledInlineTypes
	local customLinkProcessors = context:getCustomLinkProcessors()
	local customLinkMarkers = context:getCustomLinkMarkers()
	self._bracketsEnabled = enabledInlineTypes.Link == true
		or enabledInlineTypes.Image == true
		or #customLinkProcessors > 0
		or next(customLinkMarkers) ~= nil
	self._inlineContentParserFactories = self:calculateInlineContentParserFactories(context:getCustomInlineContentParserFactories())
	self._delimiterProcessors = calculateDelimiterProcessors(context:getCustomDelimiterProcessors(), enabledInlineTypes)
	self._linkProcessors = self:calculateLinkProcessors(customLinkProcessors)
	self._linkMarkers = calculateLinkMarkers(customLinkMarkers, enabledInlineTypes) -- inferred equivalent call
	self._maxInlineNesting = context:getMaxInlineNesting()
	self._limitInlineNesting = self._maxInlineNesting ~= Integer.MAX_VALUE
	self._specialCharacters = calculateSpecialCharacters(
		self._linkMarkers,
		self._delimiterProcessors,
		self._inlineContentParserFactories,
		self._bracketsEnabled
	)
	return self
end

function InlineParserImpl:calculateInlineContentParserFactories(customInlineContentParserFactories)
	local clone = table.clone(customInlineContentParserFactories)
	local enabledInlineTypes = self._enabledInlineTypes
	if enabledInlineTypes.BackslashEscape then
		table.insert(clone, BackslashInlineParser.Factory.new(enabledInlineTypes.HardLineBreak == true))
	end
	if enabledInlineTypes.Code then
		table.insert(clone, BackticksInlineParser.Factory.new())
	end
	if enabledInlineTypes.Entity then
		table.insert(clone, EntityInlineParser.Factory.new())
	end
	if enabledInlineTypes.Autolink then
		table.insert(clone, AutolinkInlineParser.Factory.new())
	end
	if enabledInlineTypes.HtmlInline then
		table.insert(clone, HtmlInlineParser.Factory.new())
	end
	return clone
end

function InlineParserImpl:calculateLinkProcessors(customLinkProcessors)
	local clone = table.clone(customLinkProcessors)
	local enabledInlineTypes = self._enabledInlineTypes
	if enabledInlineTypes.Link or enabledInlineTypes.Image then
		table.insert(clone, CoreLinkProcessor.new(enabledInlineTypes.Link == true, enabledInlineTypes.Image == true))
	end
	return clone
end

function InlineParserImpl:createInlineContentParsers()
	local inlineContentParsers = {}
	for _, inlineContentParserFactory in ipairs(self._inlineContentParserFactories) do
		local result = inlineContentParserFactory:create()
		for k in pairs(inlineContentParserFactory:getTriggerCharacters()) do
			local inlineContentParser = inlineContentParsers[k]
			if inlineContentParser == nil then
				inlineContentParser = {}
				inlineContentParsers[k] = inlineContentParser
			end
			table.insert(inlineContentParser, result)
		end
	end
	return inlineContentParsers
end

function InlineParserImpl:scanner()
	return self._scanner
end

function InlineParserImpl:parse(object, object2)
	self:reset(object)

	while true do
		local inline = self:parseInline()
		if inline == nil then
			break
		end
		for _, v in ipairs(inline) do
			object2:appendChild(v)
		end
	end

	self:processDelimiters(nil)
	self:mergeChildTextNodes(object2)
end

function InlineParserImpl:reset(object)
	self._scanner = Scanner.of(object)
	self._includeSourceSpans = #object:getSourceSpans() > 0
	self._trailingSpaces = 0
	self._lastDelimiter = nil
	self._lastBracket = nil
	table.clear(self._disallowWalked)
	table.clear(self._nestingDepths)
	table.clear(self._delimiterIndexes)
	self._delimiterCount = 0
	self._inlineParsers = self:createInlineContentParsers()
end

function InlineParserImpl:text(source)
	local text = Nodes.Text(source:getContent())
	text:setSourceSpans(source:getSourceSpans())
	return text
end

function InlineParserImpl:parseInline()
	local scanner = self._scanner
	local result = scanner:peek()

	if result == 91 and self._bracketsEnabled then
		return { self:parseOpenBracket() }
	elseif result == 93 and self._bracketsEnabled then
		return { self:parseCloseBracket() }
	elseif result == 10 then
		return { self:parseLineBreak() }
	elseif result == END then
		return nil
	end

	if self._linkMarkers[result] then
		local position = scanner:position()
		local linkMarker = self:parseLinkMarker()
		if linkMarker ~= nil then
			return linkMarker
		end

		scanner:setPosition(position)
	end

	if not self._specialCharacters[result] then
		return { self:parseText() }
	end

	local inlineParser = self._inlineParsers[result]
	if inlineParser ~= nil then
		local position = scanner:position()
		for _, v in ipairs(inlineParser) do
			local result2 = v:tryParse(self)
			if result2 ~= nil then
				local node = result2:getNode()
				scanner:setPosition(result2:getPosition())
				if self._includeSourceSpans and #node:getSourceSpans() == 0 then
					node:setSourceSpans(scanner:getSource(position, scanner:position()):getSourceSpans())
				end
				return { node }
			end

			scanner:setPosition(position)
		end
	end

	local delimiterProcessor = self._delimiterProcessors[result]
	if delimiterProcessor ~= nil then
		local delimiters = self:parseDelimiters(delimiterProcessor, result)
		if delimiters ~= nil then
			return delimiters
		end
	end

	return { self:parseText() }
end

function InlineParserImpl:parseDelimiters(delimiterProcessor, p: number)
	local result = self:scanDelimiters(delimiterProcessor, p)
	if result == nil then
		return nil
	end

	local characters = result.characters

	local delimiter = Delimiter.new(characters, p, result.canOpen, result.canClose, self._lastDelimiter)
	self._lastDelimiter = delimiter
	self._delimiterCount += 1
	self._delimiterIndexes[delimiter] = self._delimiterCount
	if delimiter.previous ~= nil then
		delimiter.previous.next = delimiter
	end

	return characters
end

function InlineParserImpl:parseOpenBracket()
	local scanner = self._scanner
	local position = scanner:position()
	scanner:next()
	local scannerPosition = scanner:position()

	local openBracket = self:text(scanner:getSource(position, scannerPosition))

	self:addBracket(Bracket.link(openBracket, position, scannerPosition, self._lastBracket, self._lastDelimiter))

	return openBracket
end

function InlineParserImpl:parseLinkMarker()
	local scanner = self._scanner
	local position = scanner:position()
	scanner:next()
	local scannerPosition = scanner:position()
	if scanner:nextChar(91) then
		local position2 = scanner:position()
		local text = self:text(scanner:getSource(position, scannerPosition))
		local text2 = self:text(scanner:getSource(scannerPosition, position2))

		self:addBracket(
			Bracket.withMarker(
				text,
				position,
				text2,
				scannerPosition,
				position2,
				self._lastBracket,
				self._lastDelimiter
			)
		)
		return { text, text2 }
	end
	return nil
end

function InlineParserImpl:parseCloseBracket()
	local scanner = self._scanner
	local position = scanner:position()
	scanner:next()
	local scannerPosition = scanner:position()

	local lastBracket = self._lastBracket
	if lastBracket == nil then
		return self:text(scanner:getSource(position, scannerPosition))
	end

	if not lastBracket.allowed then
		self:removeLastBracket()
		return self:text(scanner:getSource(position, scannerPosition))
	end

	local linkOrImage = self:parseLinkOrImage(lastBracket, position)
	if linkOrImage ~= nil then
		return linkOrImage
	end
	scanner:setPosition(scannerPosition)

	self:removeLastBracket()
	return self:text(scanner:getSource(position, scannerPosition))
end

function InlineParserImpl:parseLinkOrImage(lastBracket, textEnd)
	local scanner = self._scanner
	local linkInfo = self:parseLinkInfo(lastBracket, textEnd)
	if linkInfo == nil then
		return nil
	end
	local position = scanner:position()

	for _, linkProcessor in ipairs(self._linkProcessors) do
		local result = linkProcessor:process(linkInfo, scanner, self._context)
		if result == nil then
			scanner:setPosition(position)
		else
			local node = result:getNode()
			local position2 = result:getPosition()
			local includeMarker = result:isIncludeMarker()

			local kind = result:getType()
			if kind == LinkResult.Type.WRAP then
				scanner:setPosition(position2)
				return self:wrapBracket(lastBracket, node, includeMarker)
			elseif kind == LinkResult.Type.REPLACE then
				scanner:setPosition(position2)
				return self:replaceBracket(lastBracket, node, includeMarker)
			end
		end
	end
	return nil
end

local class = {}
class.__index = class

function class.new(destination: string, title: string?)
	return setmetatable({
		destination = destination,
		title = title,
	}, class)
end

local class2 = {}
class2.__index = class2

function class2.new(
	marker,
	openingBracket,
	scanner,
	textStart,
	textEnd,
	label: string?,
	destination: string?,
	title: string?,
	afterTextBracket
)
	return setmetatable({
		_marker = marker,
		_openingBracket = openingBracket,
		_text = nil,
		_scanner = scanner,
		_textStart = textStart,
		_textEnd = textEnd,
		_label = label,
		_destination = destination,
		_title = title,
		_afterTextBracket = afterTextBracket,
	}, class2)
end

function class2:marker()
	return self._marker
end

function class2:openingBracket()
	return self._openingBracket
end

function class2:text()
	local text = self._text
	if text ~= nil then
		return text
	end
	local content = self._scanner:getSource(self._textStart, self._textEnd):getContent()
	self._text = content
	return content
end

function class2:label()
	return self._label
end

function class2:destination()
	return self._destination
end

function class2:title()
	return self._title
end

function class2:afterTextBracket()
	return self._afterTextBracket
end

local function parseLinkDestination(scanner)
	local result = scanner:peek()
	local position = scanner:position()
	if not LinkScanner.scanLinkDestination(scanner) then
		return nil
	end

	local v

	if result == 60 then
		local content = scanner:getSource(position, scanner:position()):getContent()
		v = sub(content, 2, #content - 1)
	else
		v = scanner:getSource(position, scanner:position()):getContent()
	end

	return Escaping.unescapeString(v)
end

local function parseLinkTitle(scanner)
	local position = scanner:position()
	if not LinkScanner.scanLinkTitle(scanner) then
		return nil
	end

	local content = scanner:getSource(position, scanner:position()):getContent()
	local text = sub(content, 2, #content - 1)
	return Escaping.unescapeString(text)
end

local function parseInlineDestinationTitle(scanner)
	if not scanner:nextChar(40) then
		return nil
	end

	scanner:whitespace()
	local linkDestination = parseLinkDestination(scanner)
	if linkDestination == nil then
		return nil
	end

	local linkTitle
	local whitespace = scanner:whitespace()

	if whitespace >= 1 then
		linkTitle = parseLinkTitle(scanner)
		scanner:whitespace()
	end
	if not scanner:nextChar(41) then
		return nil
	end

	return class.new(linkDestination, linkTitle)
end

function InlineParserImpl:parseLinkInfo(lastBracket, textEnd)
	local scanner = self._scanner

	local position = scanner:position()

	local inlineDestinationTitle = parseInlineDestinationTitle(scanner)
	if inlineDestinationTitle ~= nil then
		return class2.new(
			lastBracket.markerNode,
			lastBracket.bracketNode,
			scanner,
			lastBracket.contentPosition,
			textEnd,
			nil,
			inlineDestinationTitle.destination,
			inlineDestinationTitle.title,
			position
		)
	end

	scanner:setPosition(position)

	local linkLabel = InlineParserImpl.parseLinkLabel(scanner)
	if linkLabel == nil then
		scanner:setPosition(position)
	end
	local flag = linkLabel == nil or linkLabel == ""
	if lastBracket.bracketAfter and flag and lastBracket.markerNode == nil then
		return nil
	end

	return class2.new(
		lastBracket.markerNode,
		lastBracket.bracketNode,
		scanner,
		lastBracket.contentPosition,
		textEnd,
		linkLabel,
		nil,
		nil,
		position
	)
end

function InlineParserImpl:wrapBracket(lastBracket, node, includeMarker: boolean)
	local scanner = self._scanner

	if self._limitInlineNesting and lastBracket.contentNestingDepth >= self._maxInlineNesting then
		return nil
	end

	local nextNode = lastBracket.bracketNode:getNext()
	while nextNode ~= nil do
		local nextNode2 = nextNode:getNext()
		node:appendChild(nextNode)
		nextNode = nextNode2
	end

	if self._includeSourceSpans then
		local position
		if includeMarker and lastBracket.markerPosition ~= nil then
			position = lastBracket.markerPosition
		else
			position = lastBracket.bracketPosition
		end
		node:setSourceSpans(scanner:getSource(position, scanner:position()):getSourceSpans())
	end

	self:processDelimiters(lastBracket.previousDelimiter)
	self:mergeChildTextNodes(node)

	if includeMarker and lastBracket.markerNode ~= nil then
		lastBracket.markerNode:unlink()
	end
	lastBracket.bracketNode:unlink()
	self:removeLastBracket()

	self:recordNestingDepth(node, lastBracket.contentNestingDepth + 1)

	if lastBracket.markerNode == nil then
		self:disallowPreviousLinks()
	end

	return node
end

function InlineParserImpl:replaceBracket(lastBracket, node, includeMarker: boolean)
	local scanner = self._scanner

	while self._lastDelimiter ~= nil and self._lastDelimiter ~= lastBracket.previousDelimiter do
		self:removeDelimiterKeepNode(self._lastDelimiter)
	end

	if self._includeSourceSpans then
		local position
		if includeMarker and lastBracket.markerPosition ~= nil then
			position = lastBracket.markerPosition
		else
			position = lastBracket.bracketPosition
		end
		node:setSourceSpans(scanner:getSource(position, scanner:position()):getSourceSpans())
	end

	self:removeLastBracket()

	local node2
	if includeMarker and lastBracket.markerNode ~= nil then
		node2 = lastBracket.markerNode
	else
		node2 = lastBracket.bracketNode
	end
	while node2 ~= nil do
		local nextNode = node2:getNext()
		node2:unlink()
		node2 = nextNode
	end

	self:recordNestingDepth(node, self:nestingDepthOfSiblings(node:getFirstChild(), nil) + 1)

	if lastBracket.markerNode == nil or not includeMarker then
		self:disallowPreviousLinks()
	end

	return node
end

function InlineParserImpl:addBracket(lastBracket)
	if self._lastBracket ~= nil then
		self._lastBracket.bracketAfter = true
	end
	self._lastBracket = lastBracket
end

function InlineParserImpl:removeLastBracket()
	local lastBracket = self._lastBracket
	self._lastBracket = lastBracket.previous

	if self._lastBracket ~= nil and lastBracket.contentNestingDepth > self._lastBracket.contentNestingDepth then
		self._lastBracket.contentNestingDepth = lastBracket.contentNestingDepth
	end
end

function InlineParserImpl:disallowPreviousLinks()
	local lastBracket = self._lastBracket
	while lastBracket ~= nil and not self._disallowWalked[lastBracket] do
		self._disallowWalked[lastBracket] = true
		if lastBracket.markerNode == nil then
			lastBracket.allowed = false
		end
		lastBracket = lastBracket.previous
	end
end

local function codePointCount(content: string) -- 1 equivalent call inferred from this helper
	local _, count = gsub(content, "[^\128-\191]", "")
	return count
end

function InlineParserImpl.parseLinkLabel(scanner)
	if not scanner:nextChar(91) then
		return nil
	end

	local position = scanner:position()
	if not LinkScanner.scanLinkLabelContent(scanner) then
		return nil
	end
	local scannerPosition = scanner:position()

	if not scanner:nextChar(93) then
		return nil
	end

	local content = scanner:getSource(position, scannerPosition):getContent()

	if codePointCount(content) > 999 then -- inferred equivalent call
		return nil
	end

	return content
end

function InlineParserImpl:parseLineBreak()
	self._scanner:next()

	local hardLineBreak = self._trailingSpaces >= 2 and self._enabledInlineTypes.HardLineBreak == true
	self._trailingSpaces = 0
	if hardLineBreak then
		return Nodes.HardLineBreak()
	end
	return Nodes.SoftLineBreak()
end

function InlineParserImpl:parseText()
	local scanner = self._scanner
	local specialCharacters = self._specialCharacters
	local position = scanner:position()
	scanner:next()
	local result
	while true do
		result = scanner:peek()
		if result == END or specialCharacters[result] then
			break
		end
		scanner:next()
	end

	local source = scanner:getSource(position, scanner:position())
	local content = source:getContent()

	if result == 10 then
		local v = Characters.skipBackwards(32, content, #content - 1, 0) + 1
		self._trailingSpaces = #content - v
		content = sub(content, 1, v)
	elseif result == END then
		local v = Characters.skipSpaceTabBackwards(content, #content - 1, 0) + 1
		content = sub(content, 1, v)
	end

	local text = Nodes.Text(content)
	text:setSourceSpans(source:getSourceSpans())
	return text
end

local class3 = {}

function class3.new(delimiterChar: number, p: number): number
	return delimiterChar * 6 + p
end

local class4 = {}
class4.__index = class4

function class4.new(characters, canOpen: boolean, canClose: boolean)
	return setmetatable({
		characters = characters,
		canOpen = canOpen,
		canClose = canClose,
	}, class4)
end

function InlineParserImpl:scanDelimiters(delimiterProcessor, p: number)
	local scanner = self._scanner
	local result = scanner:peekPreviousCodePoint()
	local position = scanner:position()

	local matchMultiple = scanner:matchMultiple(p)
	if delimiterProcessor:getMinLength() > matchMultiple then
		scanner:setPosition(position)
		return nil
	end

	local texts = {}
	scanner:setPosition(position)
	local position2 = position
	while scanner:nextChar(p) do
		table.insert(texts, self:text(scanner:getSource(position2, scanner:position())))
		position2 = scanner:position()
	end

	local result2 = scanner:peekCodePoint()

	local v = result == END or Characters.isPunctuationCodePoint(result)
	local v2 = result == END or Characters.isWhitespaceCodePoint(result)
	local v3 = result2 == END or Characters.isPunctuationCodePoint(result2)
	local v4 = result2 == END or Characters.isWhitespaceCodePoint(result2)

	local v5 = not v4 and (not v3 or v2 or v)
	local v6 = not v2 and (not v or v4 or v3)
	local v7, v8

	if p == 95 then
		v7 = v5 and (not v6 or v)
		v8 = v6 and (not v5 or v3)
	else
		v7 = v5 and p == delimiterProcessor:getOpeningCharacter()
		v8 = v6 and p == delimiterProcessor:getClosingCharacter()
	end

	return class4.new(texts, v7, v8)
end

function InlineParserImpl:processDelimiters(p)
	local previouses = {}

	local v = self._lastDelimiter
	while v ~= nil and v.previous ~= p do
		v = v.previous
	end

	while v ~= nil do
		local delimiterProcessor = self._delimiterProcessors[v.delimiterChar]
		if not v:canClose() or delimiterProcessor == nil then
			v = v.next
		else
			local key = class3.new(
				v.delimiterChar,
				v:originalLength() % 3 + (v:canOpen() and 3 or 0)
			)
			local previouse = previouses[key]

			local delimiterIndex
			if previouse ~= nil and delimiterProcessor._rejectsByMultipleOf3Rule == true then
				delimiterIndex = self._delimiterIndexes[previouse]
			end

			local openingCharacter = delimiterProcessor:getOpeningCharacter()

			local result = 0
			local flag = false
			local v2 = 0
			local nextNode
			local previous = v.previous

			local v3 = v:getCloser()
			local maxNestingDepthOfSiblings = 0
			while
				previous ~= nil
				and previous ~= p
				and previous ~= previouse
				and (delimiterIndex == nil or delimiterIndex < self._delimiterIndexes[previous])
			do
				if self._limitInlineNesting then
					maxNestingDepthOfSiblings = math.max(
						maxNestingDepthOfSiblings,
						self:nestingDepthOfSiblings(previous:getOpener():getNext(), v3)
					)
					v3 = previous:getOpener()
					if maxNestingDepthOfSiblings >= self._maxInlineNesting then
						break
					end
				end

				if previous:canOpen() and previous.delimiterChar == openingCharacter then
					result = delimiterProcessor:process(previous, v)
					if result > 0 then
						flag = true
						v2 = maxNestingDepthOfSiblings + 1

						nextNode = previous:getOpener():getNext()
						break
					end
				end
				previous = previous.previous
			end

			if not flag then
				previouses[key] = v.previous
				if not v:canOpen() then
					self:removeDelimiterKeepNode(v)
				end

				v = v.next
			else
				for _ = 0, result - 1 do
					local v4 = table.remove(previous.characters)
					v4:unlink()
				end
				for _ = 0, result - 1 do
					local v4 = table.remove(v.characters, 1)
					v4:unlink()
				end

				self:removeDelimitersBetween(previous, v)

				if nextNode ~= nil then
					self:recordNestingDepth(nextNode, v2)
				end

				if previous:length() == 0 then
					self:removeDelimiterAndNodes(previous)
				end

				if v:length() == 0 then
					local nextNode2 = v.next
					self:removeDelimiterAndNodes(v)
					v = nextNode2
				end
			end
		end
	end
	while self._lastDelimiter ~= nil and self._lastDelimiter ~= p do
		self:removeDelimiterKeepNode(self._lastDelimiter)
	end
end

function InlineParserImpl:recordNestingDepth(key, contentNestingDepth: number)
	if not self._limitInlineNesting then
		return
	end
	self._nestingDepths[key] = contentNestingDepth
	if self._lastBracket ~= nil and self._lastBracket.contentNestingDepth < contentNestingDepth then
		self._lastBracket.contentNestingDepth = contentNestingDepth
	end
end

function InlineParserImpl:nestingDepthOfSiblings(p, p2)
	local maxNestingDepth = 0
	local v = p
	while v ~= nil and v ~= p2 do
		local nestingDepth = self._nestingDepths[v]
		if nestingDepth ~= nil and nestingDepth > maxNestingDepth then
			maxNestingDepth = nestingDepth
		end
		v = v:getNext()
	end
	return maxNestingDepth
end

function InlineParserImpl:removeDelimitersBetween(previous, p)
	local previous2 = p.previous
	while previous2 ~= nil and previous2 ~= previous do
		local previous3 = previous2.previous
		self:removeDelimiterKeepNode(previous2)
		previous2 = previous3
	end
end

function InlineParserImpl:removeDelimiterAndNodes(p)
	self:removeDelimiter(p)
end

function InlineParserImpl:removeDelimiterKeepNode(node)
	self:removeDelimiter(node)
end

function InlineParserImpl:removeDelimiter(p)
	if p.previous ~= nil then
		p.previous.next = p.next
	end
	if p.next == nil then
		self._lastDelimiter = p.previous
	else
		p.next.previous = p.previous
	end
end

function InlineParserImpl:mergeChildTextNodes(object)
	if object:getFirstChild() == nil then
		return
	end

	local list = { object }
	while #list > 0 do
		self:mergeTextNodesInclusive(table.remove(list), list)
	end
end

function InlineParserImpl:mergeTextNodesInclusive(object, list)
	local foundFirstChild
	local foundFirstChild2
	local sum = 0

	local firstChild = object:getFirstChild()
	local lastChild = object:getLastChild()
	while firstChild ~= nil do
		if firstChild.kind == "Text" then
			local firstChild2 = firstChild
			if foundFirstChild == nil then
				foundFirstChild = firstChild2
			end
			sum += #firstChild2.literal
			foundFirstChild2 = firstChild2
		else
			self:mergeIfNeeded(foundFirstChild, foundFirstChild2, sum)
			foundFirstChild = nil
			foundFirstChild2 = nil
			sum = 0

			if firstChild:getFirstChild() ~= nil then
				table.insert(list, firstChild)
			end
		end
		if firstChild == lastChild then
			break
		end
		firstChild = firstChild:getNext()
	end

	self:mergeIfNeeded(foundFirstChild, foundFirstChild2, sum)
end

function InlineParserImpl:mergeIfNeeded(foundFirstChild, foundFirstChild2, _: number)
	if foundFirstChild ~= nil and foundFirstChild2 ~= nil and foundFirstChild ~= foundFirstChild2 then
		local literals = { foundFirstChild.literal }
		local i = 1
		local v
		if self._includeSourceSpans then
			local sourceSpans = SourceSpans.new()
			sourceSpans:addAll(foundFirstChild:getSourceSpans())
			v = sourceSpans
		end
		local nextNode = foundFirstChild:getNext()
		local nextNode2 = foundFirstChild2:getNext()
		while nextNode ~= nextNode2 do
			local previousNext = nextNode
			i += 1
			literals[i] = previousNext.literal
			if v ~= nil then
				v:addAll(previousNext:getSourceSpans())
			end

			nextNode = previousNext:getNext()
			previousNext:unlink()
		end
		local literal = table.concat(literals)
		foundFirstChild.literal = literal
		if v ~= nil then
			foundFirstChild:setSourceSpans(v:getSourceSpans())
		end
	end
end

return InlineParserImpl