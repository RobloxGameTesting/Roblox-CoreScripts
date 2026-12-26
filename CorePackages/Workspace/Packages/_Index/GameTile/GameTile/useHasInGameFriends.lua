local GameTile = script:FindFirstAncestor("GameTile")

local parent = GameTile.Parent
local React = require(parent.React)

local function useHasInGameFriends(value, dict, items)
	local result = React.useMemo(function(): boolean
		if not value or not dict or not items then
			return false
		end

		for _, item in pairs(items) do
			if item ~= value then
				local entry = dict[item]
				if entry and entry.isFriend then
					return true
				end
			end
		end

		return false
	end, { value, dict, items })

	return result
end

return useHasInGameFriends