local GetTextHeight = require(script.Parent.Parent.GetTextHeight)

local function getExpandableTextHeights(p, p2, p3, p4) -- 1 equivalent call inferred from this helper
	local product = p.BaseSize * p.Body.RelativeSize
	local textHeight = GetTextHeight(p3, p.Body.Font, product, p2)
	return textHeight, p4 * product
end

local function getCanExpand(p, p2, p3, p4): boolean
	local expandableTextHeights, v = getExpandableTextHeights(p, p2, p3, p4) -- inferred equivalent call
	return expandableTextHeights > v
end

return {
	getExpandableTextHeights = getExpandableTextHeights,
	getCanExpand = getCanExpand,
}