local Markdown = script:FindFirstAncestor("Markdown")
local parent = Markdown.Parent
local CommonMark = require(parent.CommonMark)
local FormattingTag = require(script.Parent.FormattingTag)

local LinkedHashMap = CommonMark.Renderer.Html.LinkedHashMap

local byTagName = table.freeze({ b = "strong", i = "em", u = "u", s = "del" })

local FormattingTagHtmlNodeRenderer = {}
FormattingTagHtmlNodeRenderer.__index = FormattingTagHtmlNodeRenderer

function FormattingTagHtmlNodeRenderer.new(context)
	return setmetatable({ _context = context, _html = context:getWriter() }, FormattingTagHtmlNodeRenderer)
end

function FormattingTagHtmlNodeRenderer:getNodeTypes()
	return { "FormattingTag", "FormattingTagText" }
end

function FormattingTagHtmlNodeRenderer:render(data)
	if data.kind == "FormattingTagText" then
		self._html:text(data.literal)
		return
	end
	local entry = byTagName[data.tagName]
	local extendedAttributes = self._context:extendAttributes(data, entry, LinkedHashMap.of())
	self._html:tag(entry, extendedAttributes)
	self:renderChildren(data)
	self._html:tag("/" .. entry)
end

function FormattingTagHtmlNodeRenderer:renderChildren(object)
	local firstChild = object:getFirstChild()
	while firstChild ~= nil do
		local nextNode = firstChild:getNext()
		self._context:render(firstChild)
		firstChild = nextNode
	end
end

return FormattingTagHtmlNodeRenderer