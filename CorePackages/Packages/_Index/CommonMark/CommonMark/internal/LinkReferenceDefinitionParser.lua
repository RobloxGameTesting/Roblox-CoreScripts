local CommonMark = script:FindFirstAncestor("CommonMark")
local Escaping = require(CommonMark.internal.util.Escaping)
local LinkScanner = require(CommonMark.internal.util.LinkScanner)
local Nodes = require(CommonMark.node.Nodes)
local Position = require(CommonMark.parser.beta.Position)
local Scanner = require(CommonMark.parser.beta.Scanner)
local SourceLine = require(CommonMark.parser.SourceLine)
local SourceLines = require(CommonMark.parser.SourceLines)
local SourceSpan = require(CommonMark.node.SourceSpan)

local byte, gsub, sub = string.byte, string.gsub, string.sub

local LinkReferenceDefinitionParser = {}
LinkReferenceDefinitionParser.__index = LinkReferenceDefinitionParser

LinkReferenceDefinitionParser.State = table.freeze({
	START_DEFINITION = "START_DEFINITION",
	LABEL = "LABEL",
	DESTINATION = "DESTINATION",
	START_TITLE = "START_TITLE",
	TITLE = "TITLE",
	PARAGRAPH = "PARAGRAPH",
})

local State = LinkReferenceDefinitionParser.State

function LinkReferenceDefinitionParser.new(flag: boolean?)
	return setmetatable({
		_state = if flag == false then State.PARAGRAPH else State.START_DEFINITION,
		_paragraphLines = {},
		_definitions = {},
		_sourceSpans = {},
		_label = nil,
		_destination = nil,
		_titleDelimiter = 0,
		_title = nil,
		_referenceValid = false,
	}, LinkReferenceDefinitionParser)
end

function LinkReferenceDefinitionParser:parse(paragraphLine)
	table.insert(self._paragraphLines, paragraphLine)
	if self._state == State.PARAGRAPH then
		return
	end

	local object = Scanner.of(SourceLines.of(paragraphLine))
	while object:hasNext() do
		local v

		local state = self._state
		if state == State.START_DEFINITION then
			v = self:startDefinition(object)
		elseif state == State.LABEL then
			v = self:label(object)
		elseif state == State.DESTINATION then
			v = self:destination(object)
		elseif state == State.START_TITLE then
			v = self:startTitle(object)
		elseif state == State.TITLE then
			v = self:title(object)
		else
			error(`Unknown parsing state: {state}`)
		end

		if not v then
			self._state = State.PARAGRAPH

			self:finishReference()
			return
		end
	end
end

function LinkReferenceDefinitionParser:addSourceSpan(sourceSpan)
	table.insert(self._sourceSpans, sourceSpan)
end

function LinkReferenceDefinitionParser:getParagraphLines()
	return SourceLines.ofList(self._paragraphLines)
end

function LinkReferenceDefinitionParser:getParagraphSourceSpans()
	return self._sourceSpans
end

function LinkReferenceDefinitionParser:getDefinitions()
	self:finishReference()
	return self._definitions
end

function LinkReferenceDefinitionParser:getState()
	return self._state
end

local function removeLast(p: number, list)
	if p >= #list then
		table.clear(list)
	else
		for _ = 0, p - 1 do
			table.remove(list)
		end
	end
end

function LinkReferenceDefinitionParser:removeLines(p: number)
	local sourceSpans = self._sourceSpans

	local v = table.freeze(table.move(sourceSpans, math.max(#sourceSpans - p, 0) + 1, #sourceSpans, 1, {}))
	removeLast(p, self._paragraphLines)
	removeLast(p, sourceSpans)
	return v
end

function LinkReferenceDefinitionParser:startDefinition(object): boolean
	self:finishReference()

	object:whitespace()
	if not object:nextChar(91) then
		return false
	end

	self._state = State.LABEL
	local label = {}
	self._label = label

	if not object:hasNext() then
		table.insert(label, "\n")
	end
	return true
end

local function codePointCount(text: string) -- 1 equivalent call inferred from this helper
	local _, count = gsub(text, "[^\128-\191]", "")
	return count
end

function LinkReferenceDefinitionParser:label(object): boolean
	local position = object:position()
	if not LinkScanner.scanLinkLabelContent(object) then
		return false
	end

	local label = self._label
	table.insert(label, object:getSource(position, object:position()):getContent())

	if not object:hasNext() then
		table.insert(label, "\n")
		return true
	elseif object:nextChar(93) then
		if not object:nextChar(58) then
			return false
		end

		local text = table.concat(label)

		if codePointCount(text) > 999 then -- inferred equivalent call
			return false
		end

		local labelContent = Escaping.normalizeLabelContent(text)
		if labelContent == "" then
			return false
		end

		self._state = State.DESTINATION

		object:whitespace()
		return true
	end
	return false
end

function LinkReferenceDefinitionParser:destination(object): boolean
	object:whitespace()
	local position = object:position()
	if not LinkScanner.scanLinkDestination(object) then
		return false
	end

	local content = object:getSource(position, object:position()):getContent()
	self._destination = if byte(content, 1) == 60 then sub(content, 2, #content - 1) else content

	local whitespace = object:whitespace()
	if not object:hasNext() then
		self._referenceValid = true
		table.clear(self._paragraphLines)
	elseif whitespace == 0 then
		return false
	end

	self._state = State.START_TITLE
	return true
end

function LinkReferenceDefinitionParser:startTitle(object): boolean
	object:whitespace()
	if not object:hasNext() then
		self._state = State.START_DEFINITION
		return true
	end

	self._titleDelimiter = 0
	local titleDelimiter = object:peek()
	if titleDelimiter == 34 or titleDelimiter == 39 then
		self._titleDelimiter = titleDelimiter
	elseif titleDelimiter == 40 then
		self._titleDelimiter = 41
	end

	if self._titleDelimiter ~= 0 then
		self._state = State.TITLE
		local title = {}
		self._title = title
		object:next()
		if not object:hasNext() then
			table.insert(title, "\n")
		end
	else
		self._state = State.START_DEFINITION
	end
	return true
end

function LinkReferenceDefinitionParser:title(object): boolean
	local position = object:position()
	if not LinkScanner.scanLinkTitleContent(object, self._titleDelimiter) then
		self._title = nil
		return false
	end

	local title = self._title
	table.insert(title, object:getSource(position, object:position()):getContent())

	if not object:hasNext() then
		table.insert(title, "\n")
		return true
	end

	object:next()
	object:whitespace()
	if object:hasNext() then
		self._title = nil
		return false
	end
	self._referenceValid = true
	table.clear(self._paragraphLines)

	self._state = State.START_DEFINITION
	return true
end

function LinkReferenceDefinitionParser:finishReference()
	if not self._referenceValid then
		return
	end

	local unescapedString = Escaping.unescapeString(self._destination)
	local unescapedString2 = if self._title ~= nil then Escaping.unescapeString(table.concat(self._title)) else nil
	local definition = Nodes.LinkReferenceDefinition(table.concat(self._label), unescapedString, unescapedString2)
	definition:setSourceSpans(self._sourceSpans)
	table.clear(self._sourceSpans)
	table.insert(self._definitions, definition)

	self._label = nil
	self._referenceValid = false
	self._destination = nil
	self._title = nil
end

return LinkReferenceDefinitionParser