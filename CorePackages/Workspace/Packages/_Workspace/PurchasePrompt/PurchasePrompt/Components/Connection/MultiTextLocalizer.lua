local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent

local PurchasePromptDeps = require(parent.PurchasePromptDeps)
local Roact = PurchasePromptDeps.Roact
local t = PurchasePromptDeps.t

local LocalizationContextConsumer = require(script.Parent.LocalizationContextConsumer)

local strictInterface = t.strictInterface({
	locKeys = t.table,
	render = t.callback,
})

local strictInterface2 = t.strictInterface({
	key = t.string,
	params = t.optional(t.table),
})

local function MultiTextLocalizer(props)
	assert(strictInterface(props))
	for _, locKey in pairs(props.locKeys) do
		assert(strictInterface2(locKey))
	end

	local render = props.render

	return Roact.createElement(LocalizationContextConsumer, {
		render = function(object)
			local values = {}
			for k, locKey in pairs(props.locKeys) do
				values[k] = object:Format(locKey.key, locKey.params)
			end
			return render(values)
		end,
	})
end

return MultiTextLocalizer