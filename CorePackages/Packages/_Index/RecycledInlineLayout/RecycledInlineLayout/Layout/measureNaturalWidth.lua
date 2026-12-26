local RecycledInlineLayout = script:FindFirstAncestor("RecycledInlineLayout")

local Reactive = require(RecycledInlineLayout.Utils.Reactive)
local Types = require(RecycledInlineLayout.Types)
local flatten = require(RecycledInlineLayout.Layout.flatten)
local layout = require(RecycledInlineLayout.Layout.layout)
local measureText = require(RecycledInlineLayout.Measure.measureText)

local function measureNaturalWidth(p, p2): number
	local result = flatten(p, Reactive.peek)
	local result2 = layout(result, math.huge, {}, p2 or { measureText = measureText, tokens = nil })
	return math.ceil(result2.naturalWidth)
end

return measureNaturalWidth