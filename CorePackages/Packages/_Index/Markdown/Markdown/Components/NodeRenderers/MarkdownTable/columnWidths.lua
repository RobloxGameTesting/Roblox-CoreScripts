local Markdown = script:FindFirstAncestor("Markdown")

local parent = Markdown.Parent
local Dash = require(parent.Dash)
local InlineLayout = require(parent.InlineLayout)

local getRowContext = require(script.Parent.getRowContext)
local mergeContexts = require(Markdown.Utils.mergeContexts)
local Types = require(Markdown.Types)

local HardBreakElement = InlineLayout.Components.InlineLayoutElements.HardBreakElement
local isInlineElement = InlineLayout.Utils.isInlineElement

local function measureUnwrappedWidth(items): number
	local maxSum = 0
	local sum = 0

	for _, item in items do
		if item == HardBreakElement then
			sum = 0
		else
			sum += item:getWidth()
			maxSum = math.max(maxSum, sum)
		end
	end

	return math.ceil(maxSum)
end

local function createWidthCache()
	return {
		styleKey = "",
		cellWidths = {},
	}
end

local function getStyleKey(data)
	return Dash.pretty({
		textStyles = data.textStyles,
		codeStyles = data.codeStyles,
		linkStyles = data.linkStyles,
		imageStyles = data.imageStyles,
	}, { depth = 4 })
end

local function getContentKey(child)
	local text = child.text or ""
	local text2 = `{child.name}:{#text}:{text}`

	if child.attributes then
		text2 ..= Dash.pretty(child.attributes)
	end

	for _, child2 in child.children do
		text2 ..= `({getContentKey(child2)})`
	end

	return text2
end

local function measureColumnContentWidths(p, data, state)
	local styleKey = getStyleKey(data)
	local cellWidths = if state.styleKey == styleKey then state.cellWidths else {}
	local cellWidths2 = {}
	local maxWidths = {}

	for _, child in p.children do
		local mergedContexts = mergeContexts(getRowContext(child, data), { isInline = true })

		for k, child2 in child.children do
			local text = child.name .. getContentKey(child2)
			local width = cellWidths2[text] or cellWidths[text]
			if not width then
				local result = mergedContexts.processChildren(child2, mergedContexts)

				local recycledInlineLayout = mergedContexts.recycledInlineLayout
				if recycledInlineLayout then
					width = recycledInlineLayout.measureNaturalWidth(Dash.filter(result, recycledInlineLayout.isElement))
				else
					width = measureUnwrappedWidth(Dash.filter(result, isInlineElement))
				end
			end
			cellWidths2[text] = width
			maxWidths[k] = math.max(maxWidths[k] or 0, width)
		end
	end

	state.styleKey = styleKey
	state.cellWidths = cellWidths2

	return maxWidths
end

local function computeColumnWidths(items, p: number, p2: number)
	local result = {}
	local result2 = {}
	local sum = 0
	local sum2 = 0

	for k, item in items do
		result[k] = item + p2
		result2[k] = math.min(item, 80) + p2
		sum += result[k]
		sum2 += result2[k]
	end

	if sum <= p then
		return result
	elseif sum2 >= p then
		return result2
	end

	local ratio = (p - sum2) / (sum - sum2)

	return Dash.map(result2, function(p, key)
		return math.floor(p + (result[key] - p) * ratio)
	end)
end

local function fillUnmeasuredColumns(list, limit: number)
	if limit <= #list then
		return list
	end

	local clone = table.clone(list)
	for i = #list + 1, limit do
		clone[i] = 80
	end

	return clone
end

return {
	MIN_COLUMN_CONTENT_WIDTH = 80,
	createWidthCache = createWidthCache,
	measureColumnContentWidths = measureColumnContentWidths,
	computeColumnWidths = computeColumnWidths,
	fillUnmeasuredColumns = fillUnmeasuredColumns,
}