local RecycledInlineLayout = script:FindFirstAncestor("RecycledInlineLayout")

local Types = require(RecycledInlineLayout.Types)

local dict = {}

local function register(data)
	local pool = data.pool
	local v = dict[pool]
	if v == nil then
		v = { view = data.view, specs = {}, names = {}, atomic = false }
		dict[pool] = v
	end
	assert(v.view == data.view, `{data.name}: Leaves in one pool must share a view`)
	for k, v2 in data.props do
		local spec = v.specs[k]
		assert(
			spec == nil or spec.delivery == v2.delivery,
			`{data.name}.{k}: Leaves in one pool must deliver a prop the same way`
		)

		v.specs[k] = spec or v2
	end
	table.insert(v.names, data.name)
	table.sort(v.names)
	v.atomic = v.atomic or data.split == nil
end

local function get(key)
	return dict[key]
end

return {
	register = register,
	get = get,
}