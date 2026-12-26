local Foundation = script:FindFirstAncestor("Foundation")

local BaseMenu = require(Foundation.Components.BaseMenu)
local Types = require(Foundation.Components.Types)

local function markSelectedItem(items, id)
	if id == nil then
		return items, nil
	end
	local result = {}
	local v

	for _, item in items do
		if item.id then
			local v2 = item
			if item.id == id then
				v2 = table.clone(item)
				v2.isChecked = true
				v = v2
			end
			table.insert(result, v2)
		elseif item.items then
			local items2, v2 = markSelectedItem(item.items, id)
			table.insert(result, { title = item.title, items = items2 })
			v = v or v2
		end
	end
	return result, v
end

return markSelectedItem