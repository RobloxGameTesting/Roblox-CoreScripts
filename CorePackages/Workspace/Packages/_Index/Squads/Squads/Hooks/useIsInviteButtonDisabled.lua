local Squads = script:FindFirstAncestor("Squads")
local dependencies = require(Squads.dependencies)

local Cryo = dependencies.Cryo
local React = dependencies.React

return function(p: number, items, list)
	return React.useMemo(function(): boolean
		if list == nil then
			return p == 0
		end

		local set = Cryo.List.toSet(list)

		if p < #list then
			return false
		end

		for k, _ in items do
			if not set[tostring(k)] then
				return false
			end
		end

		return true
	end, { p, items, list })
end