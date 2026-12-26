local CommonMark = script:FindFirstAncestor("CommonMark")
local AttributeProvider = require(CommonMark.renderer.html.AttributeProvider)
local AttributeProviderContext = require(CommonMark.renderer.html.AttributeProviderContext)
local AttributeProviderFactory = require(CommonMark.renderer.html.AttributeProviderFactory)
local CoreHtmlNodeRenderer = require(CommonMark.renderer.html.CoreHtmlNodeRenderer)
local DefaultUrlSanitizer = require(CommonMark.renderer.html.DefaultUrlSanitizer)
local Escaping = require(CommonMark.internal.util.Escaping)
local Extension = require(CommonMark.Extension)
local HtmlNodeRendererContext = require(CommonMark.renderer.html.HtmlNodeRendererContext)
local HtmlNodeRendererFactory = require(CommonMark.renderer.html.HtmlNodeRendererFactory)
local HtmlWriter = require(CommonMark.renderer.html.HtmlWriter)
local LinkedHashMap = require(CommonMark.internal.port.LinkedHashMap)
local Node = require(CommonMark.node.Node)
local NodeRenderer = require(CommonMark.renderer.NodeRenderer)
local NodeRendererMap = require(CommonMark.internal.renderer.NodeRendererMap)
local UrlSanitizer = require(CommonMark.renderer.html.UrlSanitizer)

local HtmlRenderer = {}
HtmlRenderer.__index = HtmlRenderer

local class = {}
class.__index = class

function class.new(self, htmlWriter)
	local self2 = setmetatable({
		_renderer = self,
		_htmlWriter = htmlWriter,
		_attributeProviders = {},
		_nodeRendererMap = NodeRendererMap.new(),
	}, class)

	for _, attributeProviderFactory in ipairs(self._attributeProviderFactories) do
		table.insert(self2._attributeProviders, attributeProviderFactory:create(self2))
	end

	for _, nodeRendererFactory in ipairs(self._nodeRendererFactories) do
		local result = nodeRendererFactory:create(self2)
		self2._nodeRendererMap:add(result)
	end
	return self2
end

function class:shouldEscapeHtml()
	return self._renderer._escapeHtml
end

function class:shouldOmitSingleParagraphP()
	return self._renderer._omitSingleParagraphP
end

function class:shouldSanitizeUrls()
	return self._renderer._sanitizeUrls
end

function class:urlSanitizer()
	return self._renderer._urlSanitizer
end

function class:encodeUrl(p: string)
	if self._renderer._percentEncodeUrls then
		return Escaping.percentEncodeUrl(p)
	end
	return p
end

function class:extendAttributes(p, p2: string, p3)
	local map = LinkedHashMap.newMap(p3)
	self:setCustomAttributes(p, p2, map)
	return map
end

function class:getWriter()
	return self._htmlWriter
end

function class:getSoftbreak()
	return self._renderer._softbreak
end

function class:render(p)
	self._nodeRendererMap:render(p)
end

function class:beforeRoot(p)
	self._nodeRendererMap:beforeRoot(p)
end

function class:afterRoot(p)
	self._nodeRendererMap:afterRoot(p)
end

function class:setCustomAttributes(p, p2: string, map)
	for _, attributeProvider in ipairs(self._attributeProviders) do
		attributeProvider:setAttributes(p, p2, map)
	end
end

local functions = {
	create = function(self, p)
		local coreHtmlNodeRenderer = CoreHtmlNodeRenderer.new(p)
		return coreHtmlNodeRenderer
	end,
}

function HtmlRenderer.new(self)
	local clone = table.clone(self._nodeRendererFactories)

	table.insert(clone, functions)

	return setmetatable({
		_softbreak = self._softbreak,
		_escapeHtml = self._escapeHtml,
		_percentEncodeUrls = self._percentEncodeUrls,
		_omitSingleParagraphP = self._omitSingleParagraphP,
		_sanitizeUrls = self._sanitizeUrls,
		_urlSanitizer = self._urlSanitizer,
		_attributeProviderFactories = table.clone(self._attributeProviderFactories),
		_nodeRendererFactories = clone,
	}, HtmlRenderer)
end

local Builder = {}
Builder.__index = Builder

function HtmlRenderer.builder()
	return Builder.new()
end

function HtmlRenderer:renderAppendable(p, list)
	local object = class.new(self, HtmlWriter.new(list))
	object:beforeRoot(p)
	object:render(p)
	object:afterRoot(p)
end

function HtmlRenderer:render(p): string
	local list = {}
	self:renderAppendable(p, list)
	return table.concat(list)
end

function Builder.new()
	return setmetatable({
		_softbreak = "\n",
		_escapeHtml = false,
		_sanitizeUrls = false,
		_urlSanitizer = DefaultUrlSanitizer.new(),
		_percentEncodeUrls = false,
		_omitSingleParagraphP = false,
		_attributeProviderFactories = {},
		_nodeRendererFactories = {},
	}, Builder)
end

function Builder.build(options)
	return HtmlRenderer.new(options)
end

function Builder:softbreak(softbreak: string)
	self._softbreak = softbreak
	return self
end

function Builder:escapeHtml(escapeHtml: boolean)
	self._escapeHtml = escapeHtml
	return self
end

function Builder:sanitizeUrls(sanitizeUrls: boolean)
	self._sanitizeUrls = sanitizeUrls
	return self
end

function Builder:urlSanitizer(urlSanitizer)
	self._urlSanitizer = urlSanitizer
	return self
end

function Builder:percentEncodeUrls(percentEncodeUrls: boolean)
	self._percentEncodeUrls = percentEncodeUrls
	return self
end

function Builder:omitSingleParagraphP(omitSingleParagraphP: boolean)
	self._omitSingleParagraphP = omitSingleParagraphP
	return self
end

function Builder:attributeProviderFactory(attributeProviderFactory)
	table.insert(self._attributeProviderFactories, attributeProviderFactory)
	return self
end

function Builder:nodeRendererFactory(nodeRendererFactory)
	table.insert(self._nodeRendererFactories, nodeRendererFactory)
	return self
end

function Builder.extensions(p, list)
	for _, item in ipairs(list) do
		local extendHtmlRenderer = item.extendHtmlRenderer
		if extendHtmlRenderer ~= nil then
			extendHtmlRenderer(p)
		end
	end
	return p
end

HtmlRenderer.Builder = Builder

return HtmlRenderer