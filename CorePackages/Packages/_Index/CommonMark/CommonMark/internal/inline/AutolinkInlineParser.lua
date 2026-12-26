local CommonMark = script:FindFirstAncestor("CommonMark")
local AsciiMatcher = require(CommonMark.text.AsciiMatcher)
local CharMatcher = require(CommonMark.text.CharMatcher)
local InlineContentParser = require(CommonMark.parser.beta.InlineContentParser)
local InlineContentParserFactory = require(CommonMark.parser.beta.InlineContentParserFactory)
local InlineParserState = require(CommonMark.parser.beta.InlineParserState)
local Nodes = require(CommonMark.node.Nodes)
local ParsedInline = require(CommonMark.parser.beta.ParsedInline)

local find, sub = string.find, string.sub

local AutolinkInlineParser = {}
AutolinkInlineParser.__index = AutolinkInlineParser

local result = AsciiMatcher.builder():c(60):c(62):build()

local function isUri(content: string): boolean -- 1 equivalent call inferred from this helper
	local _, finish = find(content, "^[A-Za-z][A-Za-z0-9.+%-]*:")
	if finish == nil then
		return false
	end
	local v = finish - 1
	if v < 2 or v > 32 then
		return false
	end
	return find(content, "[%z\1- <>]", finish + 1) == nil
end

local function isDomainLabel(text: string): boolean -- 1 equivalent call inferred from this helper
	if #text > 63 then
		return false
	end
	return find(text, "^[A-Za-z0-9]$") ~= nil or find(text, "^[A-Za-z0-9][A-Za-z0-9%-]*[A-Za-z0-9]$") ~= nil
end

local function isEmail(content: string)
	local _, finish = find(content, "^[A-Za-z0-9.!#$%%&'*+/=?^_`{|}~%-]+@")
	if finish == nil then
		return false
	end
	local v = finish + 1
	while true do
		local start = find(content, ".", v, true)
		local v2 = if start ~= nil then start - 1 else #content
		if not isDomainLabel(sub(content, v, v2)) then -- inferred equivalent call
			return false
		end
		if start == nil then
			return true
		end
		v = start + 1
	end
end

function AutolinkInlineParser.new()
	return setmetatable({}, AutolinkInlineParser)
end

function AutolinkInlineParser:tryParse(object)
	local scanner = object:scanner()
	scanner:next()
	local position = scanner:position()
	if scanner:findMatcher(result) > 0 then
		if scanner:peek() ~= 62 then
			return ParsedInline.none()
		end

		local source = scanner:getSource(position, scanner:position())
		local content = source:getContent()
		scanner:next()

		local v
		if isUri(content) then -- inferred equivalent call
			v = content
		elseif isEmail(content) then
			v = "mailto:" .. content
		end

		if v ~= nil then
			local link = Nodes.Link(v, nil)
			local text = Nodes.Text(content)
			text:setSourceSpans(source:getSourceSpans())
			link:appendChild(text)
			return ParsedInline.of(link, scanner:position())
		end
	end
	return ParsedInline.none()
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
	return AutolinkInlineParser.new()
end

AutolinkInlineParser.Factory = Factory

AutolinkInlineParser._isUri = isUri
AutolinkInlineParser._isEmail = isEmail

return AutolinkInlineParser