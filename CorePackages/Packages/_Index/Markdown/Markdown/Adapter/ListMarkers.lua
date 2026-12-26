local Markdown = script:FindFirstAncestor("Markdown")
local parent = Markdown.Parent
local CommonMark = require(parent.CommonMark)

local ListMarkers = {}

function ListMarkers.startNumber(value)
	if value.kind ~= "OrderedList" then
		return nil
	end
	return value.markerStartNumber or 1
end

function ListMarkers.bulletPrefix(p): string
	local marker = if p.kind == "BulletList" then p.marker else nil
	return marker == "*" and "* " or "- "
end

function ListMarkers.orderedPrefix(p: number): string
	return tostring(p)
end

return ListMarkers