local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local createSearchQueryStore = require(BuildExperience.Stores.GetSearchQueryStore.createSearchQueryStore)

local function useDefaultSearchQuery(p)
	local result = React.useMemo(function()
		return p or createSearchQueryStore()
	end, { p })
	local query = result.useDraftQuery()
	local debouncedQuery = result.useDebouncedQuery()

	React.useEffect(function()
		return function()
			if p == nil then
				result.destroy()
			end
		end
	end, { result, p })

	return {
		clear = result.clear,
		debouncedQuery = debouncedQuery,
		query = query,
		setQuery = result.setQuery,
	}
end

return useDefaultSearchQuery