local GameTile = script:FindFirstAncestor("GameTile")
local parent = GameTile.Parent
local React = require(parent.React)

local function useInGameUserIds(key: string, items)
	return React.useMemo(function()
		if not key or not items then
			return {}
		end

		local keys = {}
		for key2, _ in items do
			if key2 ~= key then
				table.insert(keys, key2)
			end
		end
		return keys
	end, { key, items })
end

return useInGameUserIds