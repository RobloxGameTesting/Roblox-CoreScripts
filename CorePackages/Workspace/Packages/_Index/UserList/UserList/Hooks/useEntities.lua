local UserList = script:FindFirstAncestor("UserList")
local parent = UserList.Parent

local React = require(parent.React)
local Enums = require(UserList.Common.Enums)
local Types = require(UserList.Common.Types)

local function useEntities(entities)
	local result = React.useMemo(function()
		local entitiesMap = {}

		for _, entity in entities do
			entitiesMap[entity.id] = entity
		end

		return { entitiesMap = entitiesMap }
	end, { entities })

	return result
end

return useEntities