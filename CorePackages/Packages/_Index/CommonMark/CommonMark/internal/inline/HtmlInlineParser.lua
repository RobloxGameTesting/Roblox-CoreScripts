local CommonMark = script:FindFirstAncestor("CommonMark")
local AsciiMatcher = require(CommonMark.text.AsciiMatcher)
local CharMatcher = require(CommonMark.text.CharMatcher)
local InlineContentParser = require(CommonMark.parser.beta.InlineContentParser)
local InlineContentParserFactory = require(CommonMark.parser.beta.InlineContentParserFactory)
local InlineParserState = require(CommonMark.parser.beta.InlineParserState)
local Nodes = require(CommonMark.node.Nodes)
local ParsedInline = require(CommonMark.parser.beta.ParsedInline)
local Position = require(CommonMark.parser.beta.Position)
local Scanner = require(CommonMark.parser.beta.Scanner)

local HtmlInlineParser = {}
HtmlInlineParser.__index = HtmlInlineParser

local result = AsciiMatcher.builder():range(65, 90):range(97, 122):build()

local result2 = result:newBuilder():range(48, 57):c(45):build()

local result3 = result:newBuilder():c(95):c(58):build()

local result4 = result3:newBuilder():range(48, 57):c(46):c(45):build()

local result5 = AsciiMatcher.builder()
	:c(32)
	:c(9)
	:c(10)
	:c(11)
	:c(12)
	:c(13)
	:c(34)
	:c(39)
	:c(61)
	:c(60)
	:c(62)
	:c(96)
	:build()

local function htmlInline(position, object)
	local content = object:getSource(position, object:position()):getContent()
	local htmlInline2 = Nodes.HtmlInline()
	htmlInline2.literal = content
	return ParsedInline.of(htmlInline2, object:position())
end

local function tryOpenTag(text, p)
	text:next()
	text:match(result2)
	local flag = text:whitespace() >= 1

	while flag and text:match(result3) >= 1 do
		text:match(result4)

		flag = text:whitespace() >= 1
		if text:nextChar(61) then
			text:whitespace()
			local result = text:peek()
			if result == 39 then
				text:next()
				if text:findChar(39) < 0 then
					return false
				end
				text:next()
			elseif result == 34 then
				text:next()
				if text:findChar(34) < 0 then
					return false
				end
				text:next()
			elseif text:findMatcher(p) <= 0 then
				return false
			end

			flag = text:whitespace() >= 1
		end
	end

	text:nextChar(47)
	return text:nextChar(62)
end

local function tryClosingTag(text) -- 1 equivalent call inferred from this helper
	text:next()
	if text:match(result) >= 1 then
		text:match(result2)
		text:whitespace()
		return text:nextChar(62)
	end
	return false
end

function HtmlInlineParser.new()
	local self = {
		_noProcessingInstructionEnd = false,
		_noCommentEnd = false,
		_noCdataEnd = false,
		_noDeclarationEnd = false,
	}
	return setmetatable(self, HtmlInlineParser)
end

function HtmlInlineParser:tryParse(object)
	local scanner = object:scanner()
	local position = scanner:position()

	scanner:next()

	local result6 = scanner:peek()
	if result:matches(result6) then
		if tryOpenTag(scanner, result5) then
			return htmlInline(position, scanner)
		end
	elseif result6 == 47 then
		if tryClosingTag(scanner) then -- inferred equivalent call
			return htmlInline(position, scanner)
		end
	elseif result6 == 63 then
		if self:tryProcessingInstruction(scanner) then
			return htmlInline(position, scanner)
		end
	elseif result6 == 33 then
		scanner:next()
		local result7 = scanner:peek()
		if result7 == 45 then
			if self:tryComment(scanner) then
				return htmlInline(position, scanner)
			end
		elseif result7 == 91 then
			if self:tryCdata(scanner) then
				return htmlInline(position, scanner)
			end
		elseif result:matches(result7) and self:tryDeclaration(scanner) then
			return htmlInline(position, scanner)
		end
	end

	return ParsedInline.none()
end

function HtmlInlineParser:tryProcessingInstruction(object): boolean
	if self._noProcessingInstructionEnd then
		return false
	end
	object:next()

	local char
	while true do
		char = object:findChar(63)
		if char <= 0 then
			break
		end
		object:next()
		if object:nextChar(62) then
			return true
		end
	end

	self._noProcessingInstructionEnd = char < 0
	return false
end

function HtmlInlineParser:tryComment(object): boolean
	if self._noCommentEnd then
		return false
	end

	object:next()
	if not object:nextChar(45) then
		return false
	end

	if object:nextChar(62) or object:nextString("->") then
		return true
	end

	while object:findChar(45) >= 0 do
		if object:nextString("-->") then
			return true
		end
		object:next()
	end

	self._noCommentEnd = true
	return false
end

function HtmlInlineParser:tryCdata(object): boolean
	if self._noCdataEnd then
		return false
	end

	object:next()

	if object:nextString("CDATA[") then
		while object:findChar(93) >= 0 do
			if object:nextString("]]>") then
				return true
			end
			object:next()
		end

		self._noCdataEnd = true
	end

	return false
end

function HtmlInlineParser:tryDeclaration(text): boolean
	if self._noDeclarationEnd then
		return false
	end
	text:match(result)
	if text:whitespace() <= 0 then
		return false
	end
	if text:findChar(62) >= 0 then
		text:next()
		return true
	end

	self._noDeclarationEnd = true
	return false
end

local Factory = {}
Factory.__index = Factory

function Factory.new()
	return setmetatable({}, Factory)
end

function Factory:getTriggerCharacters()
	return { [60] = true }
end

function Factory.create(_)
	return HtmlInlineParser.new()
end

HtmlInlineParser.Factory = Factory

HtmlInlineParser.tryOpenTag = tryOpenTag
HtmlInlineParser.tryClosingTag = tryClosingTag

return HtmlInlineParser