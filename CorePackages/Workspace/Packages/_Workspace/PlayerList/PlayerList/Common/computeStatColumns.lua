local parent = script.Parent.Parent
local parent2 = parent.Parent

local LeaderboardStore = require(parent2.LeaderboardStore)

local function computeStatColumns(p, p2: number)
	if not p then
		return {}
	end

	local list = {}
	p.iterateData(function(name, p)
		table.insert(list, { name = name, order = p.order(false) })
	end, false)

	table.sort(list, function(a, b)
		return a.order < b.order
	end)

	local result = {}
	for i, item in ipairs(list) do
		if i > p2 then
			break
		end
		table.insert(result, {
			name = item.name,
			order = item.order,
		})
	end

	return result
end

return computeStatColumns