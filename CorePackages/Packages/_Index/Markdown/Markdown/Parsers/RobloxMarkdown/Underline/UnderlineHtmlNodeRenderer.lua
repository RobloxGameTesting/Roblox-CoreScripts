local Markdown = script:FindFirstAncestor("Markdown")
local parent = Markdown.Parent
local CommonMark = require(parent.CommonMark)

local LinkedHashMap = CommonMark.Renderer.Html.LinkedHashMap

local UnderlineHtmlNodeRenderer = {}
UnderlineHtmlNodeRenderer.__index = UnderlineHtmlNodeRenderer

function UnderlineHtmlNodeRenderer.new(context)
	return setmetatable({ _context = context, _html = context:getWriter() }, UnderlineHtmlNodeRenderer)
end

function UnderlineHtmlNodeRenderer:getNodeTypes()
	return { "Underline" }
end

function UnderlineHtmlNodeRenderer:render(object)
	local extendedAttributes = self._context:extendAttributes(object, "u", LinkedHashMap.of())
	self._html:tag("u", extendedAttributes)
	self:renderChildren(object)
	self._html:tag("/u")
end

function UnderlineHtmlNodeRenderer:renderChildren(object)
	local firstChild = object:getFirstChild()
	while firstChild ~= nil do
		local nextNode = firstChild:getNext()
		self._context:render(firstChild)
		firstChild = nextNode
	end
end

return UnderlineHtmlNodeRenderer