local CommonMark = script:FindFirstAncestor("CommonMark")
local HtmlNodeRendererContext = require(CommonMark.renderer.html.HtmlNodeRendererContext)
local HtmlWriter = require(CommonMark.renderer.html.HtmlWriter)
local LinkedHashMap = require(CommonMark.internal.port.LinkedHashMap)
local Node = require(CommonMark.node.Node)
local StrikethroughNodeRenderer = require(CommonMark.ext.gfm.strikethrough.internal.StrikethroughNodeRenderer)

local StrikethroughHtmlNodeRenderer = setmetatable({}, { __index = StrikethroughNodeRenderer })
StrikethroughHtmlNodeRenderer.__index = StrikethroughHtmlNodeRenderer

function StrikethroughHtmlNodeRenderer.new(context)
	return setmetatable({ _context = context, _html = context:getWriter() }, StrikethroughHtmlNodeRenderer)
end

function StrikethroughHtmlNodeRenderer:render(object)
	local extendedAttributes = self._context:extendAttributes(object, "del", LinkedHashMap.of())
	self._html:tag("del", extendedAttributes)
	self:renderChildren(object)
	self._html:tag("/del")
end

function StrikethroughHtmlNodeRenderer:renderChildren(object)
	local firstChild = object:getFirstChild()
	while firstChild ~= nil do
		local nextNode = firstChild:getNext()
		self._context:render(firstChild)
		firstChild = nextNode
	end
end

return StrikethroughHtmlNodeRenderer