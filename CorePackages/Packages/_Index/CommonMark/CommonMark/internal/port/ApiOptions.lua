local CommonMark = script:FindFirstAncestor("CommonMark")
local DocumentParser = require(CommonMark.internal.DocumentParser)
local Extension = require(CommonMark.Extension)
local IncludeSourceSpans = require(CommonMark.parser.IncludeSourceSpans)
local Parser = require(CommonMark.parser.Parser)

local ApiOptions = {}

function ApiOptions.inCanonicalOrder(enabledBlockTypes)
	local enabledBlockTypeSet = {}
	for _, enabledBlockType in ipairs(enabledBlockTypes) do
		enabledBlockTypeSet[enabledBlockType] = true
	end
	local types = {}
	for _, defaultBlockParserType in ipairs(DocumentParser.getDefaultBlockParserTypes()) do
		if enabledBlockTypeSet[defaultBlockParserType] then
			table.insert(types, defaultBlockParserType)
			enabledBlockTypeSet[defaultBlockParserType] = nil
		end
	end
	for _, enabledBlockType in ipairs(enabledBlockTypes) do
		if enabledBlockTypeSet[enabledBlockType] then
			table.insert(types, enabledBlockType)
			enabledBlockTypeSet[enabledBlockType] = nil
		end
	end
	return types
end

local function buildParser(data)
	local builder = Parser.builder()
	if data.extensions ~= nil then
		builder:extensions(data.extensions)
	end
	if data.enabledBlockTypes ~= nil then
		builder:enabledBlockTypes(ApiOptions.inCanonicalOrder(data.enabledBlockTypes))
	end
	if data.enabledInlineTypes ~= nil then
		builder:enabledInlineTypes(data.enabledInlineTypes)
	end
	if data.linkReferenceDefinitions ~= nil then
		builder:linkReferenceDefinitions(data.linkReferenceDefinitions)
	end
	if data.includeSourceSpans ~= nil then
		builder:includeSourceSpans(data.includeSourceSpans)
	end
	if data.maxOpenBlockParsers ~= nil then
		builder:maxOpenBlockParsers(data.maxOpenBlockParsers)
	end
	if data.maxInlineNesting ~= nil then
		builder:maxInlineNesting(data.maxInlineNesting)
	end
	return builder:build()
end

local function buildHtmlRenderer(data)
	local builder = require(CommonMark.renderer.html.HtmlRenderer).builder()
	if data.extensions ~= nil then
		builder:extensions(data.extensions)
	end
	if data.softbreak ~= nil then
		builder:softbreak(data.softbreak)
	end
	if data.escapeHtml ~= nil then
		builder:escapeHtml(data.escapeHtml)
	end
	if data.sanitizeUrls ~= nil then
		builder:sanitizeUrls(data.sanitizeUrls)
	end
	if data.percentEncodeUrls ~= nil then
		builder:percentEncodeUrls(data.percentEncodeUrls)
	end
	return builder:build()
end

local v = table.freeze({ __mode = "k" })
local v2 = table.freeze({})

local object = setmetatable({}, v)
local object2 = setmetatable({}, v)

function ApiOptions.getParser(p)
	local data = if p ~= nil then p else v2
	local parser = object[data]
	if parser == nil then
		parser = buildParser(data)
		object[data] = parser
	end
	return parser
end

function ApiOptions.getHtmlRenderer(p)
	local data = if p ~= nil then p else v2
	local htmlRenderer = object2[data]
	if htmlRenderer == nil then
		htmlRenderer = buildHtmlRenderer(data)
		object2[data] = htmlRenderer
	end
	return htmlRenderer
end

return ApiOptions