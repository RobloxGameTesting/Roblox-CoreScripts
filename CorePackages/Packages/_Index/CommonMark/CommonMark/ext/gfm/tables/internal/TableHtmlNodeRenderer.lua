local CommonMark = script:FindFirstAncestor("CommonMark")
local HtmlNodeRendererContext = require(CommonMark.renderer.html.HtmlNodeRendererContext)
local HtmlWriter = require(CommonMark.renderer.html.HtmlWriter)
local LinkedHashMap = require(CommonMark.internal.port.LinkedHashMap)
local Node = require(CommonMark.node.Node)
local TableBlock = require(CommonMark.ext.gfm.tables.TableBlock)
local TableBody = require(CommonMark.ext.gfm.tables.TableBody)
local TableCell = require(CommonMark.ext.gfm.tables.TableCell)
local TableHead = require(CommonMark.ext.gfm.tables.TableHead)
local TableNodeRenderer = require(CommonMark.ext.gfm.tables.internal.TableNodeRenderer)
local TableRow = require(CommonMark.ext.gfm.tables.TableRow)

local TableHtmlNodeRenderer = setmetatable({}, { __index = TableNodeRenderer })
TableHtmlNodeRenderer.__index = TableHtmlNodeRenderer

local byAlignment = {
	LEFT = "left",
	CENTER = "center",
	RIGHT = "right",
}

function TableHtmlNodeRenderer.new(context)
	return setmetatable({ _htmlWriter = context:getWriter(), _context = context }, TableHtmlNodeRenderer)
end

local function getAttributes(object, object2, p: string)
	return object._context:extendAttributes(object2, p, LinkedHashMap.of())
end

local function getCellAttributes(object, object2, p: string)
	local alignment = object2.alignment
	if alignment ~= nil then
		local linkedHashMap = LinkedHashMap.new()
		linkedHashMap:put("align", byAlignment[alignment])
		return object._context:extendAttributes(object2, p, linkedHashMap)
	end
	return object._context:extendAttributes(object2, p, LinkedHashMap.of())
end

function TableHtmlNodeRenderer:renderBlock(object)
	self._htmlWriter:line()
	self._htmlWriter:tag("table", getAttributes(self, object, "table"))
	self:renderChildren(object)
	self._htmlWriter:tag("/table")
	self._htmlWriter:line()
end

function TableHtmlNodeRenderer:renderHead(object)
	self._htmlWriter:line()
	self._htmlWriter:tag("thead", getAttributes(self, object, "thead"))
	self:renderChildren(object)
	self._htmlWriter:tag("/thead")
	self._htmlWriter:line()
end

function TableHtmlNodeRenderer:renderBody(object)
	self._htmlWriter:line()
	self._htmlWriter:tag("tbody", getAttributes(self, object, "tbody"))
	self:renderChildren(object)
	self._htmlWriter:tag("/tbody")
	self._htmlWriter:line()
end

function TableHtmlNodeRenderer:renderRow(object)
	self._htmlWriter:line()
	self._htmlWriter:tag("tr", getAttributes(self, object, "tr"))
	self:renderChildren(object)
	self._htmlWriter:tag("/tr")
	self._htmlWriter:line()
end

function TableHtmlNodeRenderer:renderCell(object)
	local text = object.header and "th" or "td"
	self._htmlWriter:line()
	self._htmlWriter:tag(text, getCellAttributes(self, object, text))
	self:renderChildren(object)
	self._htmlWriter:tag("/" .. text)
	self._htmlWriter:line()
end

function TableHtmlNodeRenderer:renderChildren(object)
	local firstChild = object:getFirstChild()
	while firstChild ~= nil do
		local nextNode = firstChild:getNext()
		self._context:render(firstChild)
		firstChild = nextNode
	end
end

return TableHtmlNodeRenderer