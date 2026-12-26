local CommonMark = script:FindFirstAncestor("CommonMark")
local AbstractVisitor = require(CommonMark.node.AbstractVisitor)
local HtmlNodeRendererContext = require(CommonMark.renderer.html.HtmlNodeRendererContext)
local HtmlWriter = require(CommonMark.renderer.html.HtmlWriter)
local LinkedHashMap = require(CommonMark.internal.port.LinkedHashMap)
local Nodes = require(CommonMark.node.Nodes)

local find, sub = string.find, string.sub

local class = setmetatable({}, { __index = AbstractVisitor })
class.__index = class

function class.new()
	return setmetatable({ _sb = {}, _n = 0 }, class)
end

function class:getAltText(): string
	return table.concat(self._sb)
end

local function orNull(literal: string?): string? -- 2 equivalent calls inferred from this helper
	return if literal ~= nil then literal else "null"
end

function class:visitText(node)
	self._n += 1
	self._sb[self._n] = orNull(node.literal) -- inferred equivalent call
end

function class:visitCode(node)
	self._n += 1
	self._sb[self._n] = orNull(node.literal) -- inferred equivalent call
end

function class:visitSoftLineBreak(_)
	self._n += 1
	self._sb[self._n] = "\n"
end

function class:visitHardLineBreak(_)
	self._n += 1
	self._sb[self._n] = "\n"
end

local CoreHtmlNodeRenderer = setmetatable({}, { __index = AbstractVisitor })
CoreHtmlNodeRenderer.__index = CoreHtmlNodeRenderer

function CoreHtmlNodeRenderer.new(context)
	return setmetatable({ context = context, _html = context:getWriter() }, CoreHtmlNodeRenderer)
end

local nodeTypes = table.freeze({
	"Document",
	"Heading",
	"Paragraph",
	"BlockQuote",
	"BulletList",
	"FencedCodeBlock",
	"HtmlBlock",
	"ThematicBreak",
	"IndentedCodeBlock",
	"Link",
	"ListItem",
	"OrderedList",
	"Image",
	"Emphasis",
	"StrongEmphasis",
	"Text",
	"Code",
	"HtmlInline",
	"SoftLineBreak",
	"HardLineBreak",
})

function CoreHtmlNodeRenderer:getNodeTypes()
	return nodeTypes
end

function CoreHtmlNodeRenderer:render(object)
	object:accept(self)
end

function CoreHtmlNodeRenderer:visitDocument(node)
	self:visitChildren(node)
end

function CoreHtmlNodeRenderer:visitHeading(node)
	local text = `h{node.level}`
	self._html:line()
	self._html:tag(text, self:getAttrs(node, text))
	self:visitChildren(node)
	self._html:tag("/" .. text)
	self._html:line()
end

function CoreHtmlNodeRenderer:visitParagraph(node)
	local parent = node:getParent()
	local inTightList = self:isInTightList(node)
		or self.context:shouldOmitSingleParagraphP()
			and parent ~= nil
			and parent.kind == "Document"
			and node:getPrevious() == nil
			and node:getNext() == nil

	if not inTightList then
		self._html:line()
		self._html:tag("p", self:getAttrs(node, "p"))
	end
	self:visitChildren(node)
	if not inTightList then
		self._html:tag("/p")
		self._html:line()
	end
end

function CoreHtmlNodeRenderer:visitBlockQuote(node)
	self._html:line()
	self._html:tag("blockquote", self:getAttrs(node, "blockquote"))
	self._html:line()
	self:visitChildren(node)
	self._html:line()
	self._html:tag("/blockquote")
	self._html:line()
end

function CoreHtmlNodeRenderer:visitBulletList(node)
	self:renderListBlock(node, "ul", self:getAttrs(node, "ul"))
end

function CoreHtmlNodeRenderer:visitFencedCodeBlock(node)
	local literal = node.literal
	local linkedHashMap = LinkedHashMap.new()
	local info = node.info
	if info ~= nil and info ~= "" then
		local v = (find(info, " ", 1, true) or 0) - 1

		local v2 = if v == -1 then info else sub(info, 1, v)

		linkedHashMap:put("class", "language-" .. v2)
	end
	self:renderCodeBlock(literal, node, linkedHashMap)
end

function CoreHtmlNodeRenderer:visitHtmlBlock(node)
	self._html:line()
	if self.context:shouldEscapeHtml() then
		self._html:tag("p", self:getAttrs(node, "p"))
		self._html:text(node.literal)
		self._html:tag("/p")
	else
		self._html:raw(node.literal)
	end
	self._html:line()
end

function CoreHtmlNodeRenderer:visitThematicBreak(node)
	self._html:line()
	self._html:tag("hr", self:getAttrs(node, "hr"), true)
	self._html:line()
end

function CoreHtmlNodeRenderer:visitIndentedCodeBlock(node)
	self:renderCodeBlock(node.literal, node, LinkedHashMap.of())
end

function CoreHtmlNodeRenderer:visitLink(node)
	local linkedHashMap = LinkedHashMap.new()
	local destination = node.destination

	if self.context:shouldSanitizeUrls() then
		destination = self.context:urlSanitizer():sanitizeLinkUrl(destination)
		linkedHashMap:put("rel", "nofollow")
	end

	destination = self.context:encodeUrl(destination)
	linkedHashMap:put("href", destination)
	if node.title ~= nil then
		linkedHashMap:put("title", node.title)
	end
	self._html:tag("a", self:getAttrs(node, "a", linkedHashMap))
	self:visitChildren(node)
	self._html:tag("/a")
end

function CoreHtmlNodeRenderer:visitListItem(node)
	self._html:tag("li", self:getAttrs(node, "li"))
	self:visitChildren(node)
	self._html:tag("/li")
	self._html:line()
end

function CoreHtmlNodeRenderer:visitOrderedList(node)
	local markerStartNumber = if node.markerStartNumber ~= nil then node.markerStartNumber else 1
	local linkedHashMap = LinkedHashMap.new()
	if markerStartNumber ~= 1 then
		linkedHashMap:put("start", tostring(markerStartNumber))
	end
	self:renderListBlock(node, "ol", self:getAttrs(node, "ol", linkedHashMap))
end

function CoreHtmlNodeRenderer:visitImage(node)
	local destination = node.destination

	local object = class.new()
	node:accept(object)
	local altText = object:getAltText()

	local linkedHashMap = LinkedHashMap.new()
	if self.context:shouldSanitizeUrls() then
		destination = self.context:urlSanitizer():sanitizeImageUrl(destination)
	end

	linkedHashMap:put("src", self.context:encodeUrl(destination))
	linkedHashMap:put("alt", altText)
	if node.title ~= nil then
		linkedHashMap:put("title", node.title)
	end

	self._html:tag("img", self:getAttrs(node, "img", linkedHashMap), true)
end

function CoreHtmlNodeRenderer:visitEmphasis(node)
	self._html:tag("em", self:getAttrs(node, "em"))
	self:visitChildren(node)
	self._html:tag("/em")
end

function CoreHtmlNodeRenderer:visitStrongEmphasis(node)
	self._html:tag("strong", self:getAttrs(node, "strong"))
	self:visitChildren(node)
	self._html:tag("/strong")
end

function CoreHtmlNodeRenderer:visitText(node)
	self._html:text(node.literal)
end

function CoreHtmlNodeRenderer:visitCode(node)
	self._html:tag("code", self:getAttrs(node, "code"))
	self._html:text(node.literal)
	self._html:tag("/code")
end

function CoreHtmlNodeRenderer:visitHtmlInline(node)
	if self.context:shouldEscapeHtml() then
		self._html:text(node.literal)
	else
		self._html:raw(node.literal)
	end
end

function CoreHtmlNodeRenderer:visitSoftLineBreak(_)
	self._html:raw(self.context:getSoftbreak())
end

function CoreHtmlNodeRenderer:visitHardLineBreak(node)
	self._html:tag("br", self:getAttrs(node, "br"), true)
	self._html:line()
end

function CoreHtmlNodeRenderer:visitChildren(node)
	local firstChild = node:getFirstChild()
	while firstChild ~= nil do
		local nextNode = firstChild:getNext()
		self.context:render(firstChild)
		firstChild = nextNode
	end
end

function CoreHtmlNodeRenderer:renderCodeBlock(literal: string, p, p2)
	self._html:line()
	self._html:tag("pre", self:getAttrs(p, "pre"))
	self._html:tag("code", self:getAttrs(p, "code", p2))
	self._html:text(literal)
	self._html:tag("/code")
	self._html:tag("/pre")
	self._html:line()
end

function CoreHtmlNodeRenderer:renderListBlock(object, p: string, attrs)
	self._html:line()
	self._html:tag(p, attrs)
	self._html:line()
	self:visitChildren(object)
	self._html:line()
	self._html:tag("/" .. p)
	self._html:line()
end

function CoreHtmlNodeRenderer:isInTightList(object)
	local parent = object:getParent()
	if parent ~= nil then
		local parent2 = parent:getParent()
		if parent2 ~= nil and (parent2.kind == "BulletList" or parent2.kind == "OrderedList") then
			return parent2.tight
		end
	end
	return false
end

function CoreHtmlNodeRenderer:getAttrs(p, p2: string, p3)
	return self.context:extendAttributes(
		p,
		p2,
		if p3 ~= nil then p3 else LinkedHashMap.of()
	)
end

return CoreHtmlNodeRenderer