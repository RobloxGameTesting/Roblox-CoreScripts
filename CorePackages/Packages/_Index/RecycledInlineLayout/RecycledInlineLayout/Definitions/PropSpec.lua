local RecycledInlineLayout = script:FindFirstAncestor("RecycledInlineLayout")
local parent = RecycledInlineLayout.Parent

local Dash = require(parent.Dash)

local Types = require(RecycledInlineLayout.Types)

local layoutSet = { none = true, measure = true, split = true }
local deliverySet = { binding = true, state = true, callback = true }

local testId = { layout = "none", delivery = "binding" }

local function normalize(p: string, p2)
	if p2.testId ~= nil then
		warn(
			`RecycledInlineLayout: {p} declares testId, which every Leaf and Span has built in; the declaration is ignored`
		)
	end
	p2 = table.clone(p2)
	p2.testId = testId
	local dict = {}

	for k, v in p2 do
		local layout = v.layout
		local delivery = v.delivery
		assert(layout ~= nil, `{p}.{k}: layout is required ("none", "measure" or "split")`)
		assert(delivery ~= nil, `{p}.{k}: delivery is required ("binding", "state" or "callback")`)
		assert(layoutSet[layout], `{p}.{k}: unknown layout impact "{layout}"`)
		assert(deliverySet[delivery], `{p}.{k}: unknown delivery "{delivery}"`)
		assert(delivery ~= "callback" or layout == "none", `{p}.{k}: a callback prop cannot affect layout`)
		dict[k] = table.freeze({
			layout = layout,
			delivery = delivery,
			equals = v.equals or Dash.shallowEqual,
		})
	end
	return table.freeze(dict)
end

return { normalize = normalize }