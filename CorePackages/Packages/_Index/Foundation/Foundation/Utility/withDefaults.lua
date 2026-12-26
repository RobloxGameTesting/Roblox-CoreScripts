local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local Dash = require(parent.Dash)
local ReactIs = require(parent.ReactIs)

local function isTableNotBinding(p): boolean -- 2 equivalent calls inferred from this helper
	return type(p) == "table" and not ReactIs.isBinding(p)
end

local function deepJoin(items, items2)
	local clone = table.clone(items)

	for k, item in items2 do
		if isTableNotBinding(item) and isTableNotBinding(clone[k]) then -- inferred equivalent call
			clone[k] = deepJoin(clone[k], item)
		else
			clone[k] = item
		end
	end
	return clone
end

local function withDefaults(dict, items)
	local items2 = {}

	if type(dict) == "table" and type(items) == "table" then
		for k, _ in items do
			items2[k] = dict[k]
		end
	end

	local clone = deepJoin(items, items2)

	return (Dash.union(dict, clone))
end

return withDefaults