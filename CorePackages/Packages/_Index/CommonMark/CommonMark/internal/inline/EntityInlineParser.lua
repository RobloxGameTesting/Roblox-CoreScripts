local CommonMark = script:FindFirstAncestor("CommonMark")
local AsciiMatcher = require(CommonMark.text.AsciiMatcher)
local CharMatcher = require(CommonMark.text.CharMatcher)
local Html5Entities = require(CommonMark.internal.util.Html5Entities)
local InlineContentParser = require(CommonMark.parser.beta.InlineContentParser)
local InlineContentParserFactory = require(CommonMark.parser.beta.InlineContentParserFactory)
local InlineParserState = require(CommonMark.parser.beta.InlineParserState)
local Nodes = require(CommonMark.node.Nodes)
local ParsedInline = require(CommonMark.parser.beta.ParsedInline)
local Position = require(CommonMark.parser.beta.Position)
local Scanner = require(CommonMark.parser.beta.Scanner)

local EntityInlineParser = {}
EntityInlineParser.__index = EntityInlineParser

local result = AsciiMatcher.builder()
	:range(48, 57)
	:range(65, 70)
	:range(97, 102)
	:build()
local result2 = AsciiMatcher.builder():range(48, 57):build()
local result3 = AsciiMatcher.builder():range(65, 90):range(97, 122):build()
local result4 = result3:newBuilder():range(48, 57):build()

function EntityInlineParser.new()
	return setmetatable({}, EntityInlineParser)
end

function EntityInlineParser:tryParse(object)
	local scanner = object:scanner()
	local position = scanner:position()

	scanner:next()

	local result5 = scanner:peek()
	if result5 == 35 then
		scanner:next()
		if scanner:nextChar(120) or scanner:nextChar(88) then
			local match = scanner:match(result)
			if match >= 1 and match <= 6 and scanner:nextChar(59) then
				return self:entity(scanner, position)
			end
		else
			local match = scanner:match(result2)
			if match >= 1 and match <= 7 and scanner:nextChar(59) then
				return self:entity(scanner, position)
			end
		end
	elseif result3:matches(result5) then
		scanner:match(result4)
		if scanner:nextChar(59) then
			return self:entity(scanner, position)
		end
	end

	return ParsedInline.none()
end

function EntityInlineParser:entity(object, position)
	local content = object:getSource(position, object:position()):getContent()
	return ParsedInline.of(Nodes.Text(Html5Entities.entityToString(content)), object:position())
end

local Factory = {}
Factory.__index = Factory

function Factory.new()
	return setmetatable({}, Factory)
end

function Factory:getTriggerCharacters()
	return { [38] = true }
end

function Factory.create(_)
	return EntityInlineParser.new()
end

EntityInlineParser.Factory = Factory

return EntityInlineParser