local Markdown = script:FindFirstAncestor("Markdown")
local parent = Markdown.Parent
local CommonMark = require(parent.CommonMark)
local Mention = require(script.Parent.Mention)

local LinkedHashMap = CommonMark.Renderer.Html.LinkedHashMap

local MentionHtmlNodeRenderer = {}
MentionHtmlNodeRenderer.__index = MentionHtmlNodeRenderer

function MentionHtmlNodeRenderer.new(context)
	return setmetatable({ _context = context, _html = context:getWriter() }, MentionHtmlNodeRenderer)
end

function MentionHtmlNodeRenderer:getNodeTypes()
	return { "Mention" }
end

function MentionHtmlNodeRenderer:render(p)
	local linkedHashMap = LinkedHashMap.new()
	linkedHashMap:put("id", p.id)
	if p.name ~= nil then
		linkedHashMap:put("name", p.name)
	end
	self._html:tag("mention", self._context:extendAttributes(p, "mention", linkedHashMap))
	self._html:tag("/mention")
end

return MentionHtmlNodeRenderer