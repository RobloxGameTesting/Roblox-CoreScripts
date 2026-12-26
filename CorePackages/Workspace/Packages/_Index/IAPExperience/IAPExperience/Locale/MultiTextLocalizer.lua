local parent = script.Parent.Parent

local parent2 = parent.Parent
local Roact = require(parent2.Roact)
local t = require(parent2.t)

local LocaleRoactContext = require(script.Parent.LocaleRoactContext)

local strictInterface = t.strictInterface({
	keys = t.table,
	render = t.callback,
})

local strictInterface2 = t.strictInterface({
	key = t.string,
	params = t.optional(t.table),
})

local function MultiTextLocalizer(props)
	assert(strictInterface(props))
	for _, key in pairs(props.keys) do
		assert(strictInterface2(key))
	end

	local render = props.render

	return Roact.createElement(LocaleRoactContext.Consumer, {
		render = function(object)
			local values = {}
			for k, key in pairs(props.keys) do
				values[k] = object:Format(key.key, key.params)
			end
			return render(values)
		end,
	})
end

return MultiTextLocalizer