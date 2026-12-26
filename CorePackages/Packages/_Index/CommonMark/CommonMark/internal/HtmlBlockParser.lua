local CommonMark = script:FindFirstAncestor("CommonMark")
local AbstractBlockParser = require(CommonMark.parser.block.AbstractBlockParser)
local AsciiMatcher = require(CommonMark.text.AsciiMatcher)
local BlockContent = require(CommonMark.internal.BlockContent)
local BlockContinue = require(CommonMark.parser.block.BlockContinue)
local BlockParserFactory = require(CommonMark.parser.block.BlockParserFactory)
local BlockStart = require(CommonMark.parser.block.BlockStart)
local CharMatcher = require(CommonMark.text.CharMatcher)
local HtmlInlineParser = require(CommonMark.internal.inline.HtmlInlineParser)
local MatchedBlockParser = require(CommonMark.parser.block.MatchedBlockParser)
local Nodes = require(CommonMark.node.Nodes)
local ParserState = require(CommonMark.parser.block.ParserState)
local Scanner = require(CommonMark.parser.beta.Scanner)
local SourceLine = require(CommonMark.parser.SourceLine)

local byte = string.byte
local find = string.find
local gsub = string.gsub
local lower = string.lower
local sub = string.sub

local function isWhitespace(byte: number?): boolean -- 2 equivalent calls inferred from this helper
	return byte == 32 or byte == 9 or byte == 10 or byte == 11 or byte == 12 or byte == 13
end

local set = {
	["\n"] = true,
	["\r"] = true,
	["\r\n"] = true,
	["\194\133"] = true,
	["\226\128\168"] = true,
	["\226\128\169"] = true,
}

local function isDollar(text: string, p: number): boolean -- 3 equivalent calls inferred from this helper
	if p == #text then
		return true
	end
	if byte(text, p + 1) == 10 and p > 0 and byte(text, p - 1 + 1) == 13 then
		return false
	end
	return set[sub(text, p + 1)] == true
end

local function nameAt(text: string, p: number) -- 2 equivalent calls inferred from this helper
	local _, finish = find(text, "^[A-Za-z0-9]*", p + 1)

	return lower(sub(text, p + 1, finish)), finish
end

local set2 = {
	script = true,
	pre = true,
	style = true,
	textarea = true,
}

local function isType1Opener(text: string)
	if byte(text, 1) ~= 60 then
		return false
	end
	local key, finish = nameAt(text, 1) -- inferred equivalent call
	if not set2[key] then
		return false
	end
	local byte2 = byte(text, finish + 1)
	return isWhitespace(byte2) or byte2 == 62 or isDollar(text, finish) -- inferred equivalent call
end

local function findType1Closer(text: string): boolean
	local text2 = lower(text)
	return find(text2, "</script>", 1, true) ~= nil
		or find(text2, "</pre>", 1, true) ~= nil
		or find(text2, "</style>", 1, true) ~= nil
		or find(text2, "</textarea>", 1, true) ~= nil
end

local function isType2Opener(text: string): boolean
	return sub(text, 1, 4) == "<!--"
end

local function findType2Closer(text: string): boolean
	return find(text, "-->", 1, true) ~= nil
end

local function isType3Opener(text: string): boolean
	return sub(text, 1, 2) == "<?"
end

local function findType3Closer(text: string): boolean
	return find(text, "?>", 1, true) ~= nil
end

local function isType4Opener(text: string): boolean
	return find(text, "^<![A-Z]") ~= nil
end

local function findType4Closer(text: string): boolean
	return find(text, ">", 1, true) ~= nil
end

local function isType5Opener(text: string): boolean
	return sub(text, 1, 9) == "<![CDATA["
end

local function findType5Closer(text: string): boolean
	return find(text, "]]>", 1, true) ~= nil
end

local set3 = {}

for _, key in {
	"address",
	"article",
	"aside",
	"base",
	"basefont",
	"blockquote",
	"body",
	"caption",
	"center",
	"col",
	"colgroup",
	"dd",
	"details",
	"dialog",
	"dir",
	"div",
	"dl",
	"dt",
	"fieldset",
	"figcaption",
	"figure",
	"footer",
	"form",
	"frame",
	"frameset",
	"h1",
	"h2",
	"h3",
	"h4",
	"h5",
	"h6",
	"head",
	"header",
	"hr",
	"html",
	"iframe",
	"legend",
	"li",
	"link",
	"main",
	"menu",
	"menuitem",
	"nav",
	"noframes",
	"ol",
	"optgroup",
	"option",
	"p",
	"param",
	"search",
	"section",
	"summary",
	"table",
	"tbody",
	"td",
	"tfoot",
	"th",
	"thead",
	"title",
	"tr",
	"track",
	"ul",
} do
	set3[key] = true
end

local function isType6Opener(text: string)
	if byte(text, 1) ~= 60 then
		return false
	end
	local v = if byte(text, 2) == 47 then 2 else 1
	local key, finish = nameAt(text, v) -- inferred equivalent call
	if not set3[key] then
		return false
	end
	local byte2 = byte(text, finish + 1)
	return isWhitespace(byte2) -- inferred equivalent call
		or byte2 == 62
		or byte2 == 47 and byte(text, finish + 1 + 1) == 62
		or isDollar(text, finish) -- inferred equivalent call
end

local result = AsciiMatcher.builder():range(65, 90):range(97, 122):build()

local result2 = AsciiMatcher.builder():range(0, 32):anyOf("\"'=<>`"):build()

local function isType7Opener(text: string)
	if byte(text, 1) ~= 60 then
		return false
	end
	local text2 = if find(text, "\0", 1, true) ~= nil then gsub(text, "%z", "\1") else text
	local scanner = Scanner.new({ SourceLine.of(text2, nil) }, 0, 1)
	local result3 = scanner:peek()

	local v
	if result:matches(result3) then
		v = HtmlInlineParser.tryOpenTag(scanner, result2)
	else
		v = result3 == 47 and HtmlInlineParser.tryClosingTag(scanner)
	end

	if not v then
		return false
	end
	scanner:whitespace()
	return isDollar(text2, scanner:position().index) -- inferred equivalent call
end

local list = {
	{ opener = isType1Opener, closer = findType1Closer },
	{ opener = isType2Opener, closer = findType2Closer },
	{ opener = isType3Opener, closer = findType3Closer },
	{ opener = isType4Opener, closer = findType4Closer },
	{ opener = isType5Opener, closer = findType5Closer },
	{
		opener = isType6Opener,
		closer = nil,
	},
	{
		opener = isType7Opener,
		closer = nil,
	},
}

local HtmlBlockParser = setmetatable({}, { __index = AbstractBlockParser })
HtmlBlockParser.__index = HtmlBlockParser

function HtmlBlockParser.new(closingPattern)
	return setmetatable({
		_block = Nodes.HtmlBlock(),
		_closingPattern = closingPattern,
		_finished = false,
		_content = BlockContent.new(),
	}, HtmlBlockParser)
end

function HtmlBlockParser:getBlock()
	return self._block
end

function HtmlBlockParser:tryContinue(object)
	if self._finished then
		return BlockContinue.none()
	end

	if object:isBlank() and self._closingPattern == nil then
		return BlockContinue.none()
	end
	return BlockContinue.atIndex(object:getIndex())
end

function HtmlBlockParser:addLine(object)
	self._content:add(object:getContent())

	local closingPattern = self._closingPattern
	if closingPattern ~= nil and closingPattern(object:getContent()) then
		self._finished = true
	end
end

function HtmlBlockParser:closeBlock()
	self._block.literal = self._content:getString()
	self._content = nil
end

local Factory = {}
Factory.__index = Factory

function Factory.new()
	return setmetatable({}, Factory)
end

function Factory:tryStart(object, object2)
	local nextNonSpaceIndex = object:getNextNonSpaceIndex()
	local content = object:getLine():getContent()

	if object:getIndent() < 4 and byte(content, nextNonSpaceIndex + 1) == 60 then
		for i = 1, 7 do
			if
				i == 7
				and (
					object2:getMatchedBlockParser():getBlock().kind == "Paragraph"
					or object:getActiveBlockParser():canHaveLazyContinuationLines()
				)
			then
				continue
			end

			local opener = list[i].opener
			local closer = list[i].closer
			local opener2 = opener(sub(content, nextNonSpaceIndex + 1))
			if opener2 then
				return BlockStart.of(HtmlBlockParser.new(closer)):atIndex(object:getIndex())
			end
		end
	end
	return BlockStart.none()
end

HtmlBlockParser.Factory = Factory

HtmlBlockParser._BLOCK_PATTERNS = list

return HtmlBlockParser