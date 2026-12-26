local ShareSheet = script:FindFirstAncestor("ShareSheet")
local parent = ShareSheet.Parent

local React = require(parent.React)

local defineFastInt = game:DefineFastInt("ShareSheetPeoplePickerSearchDebounceMs", 250)

local function usePeoplePickerSearch()
	local query, setQuery = React.useState("")
	local debouncedQuery, setDebouncedQuery = React.useState("")

	React.useEffect(function()
		if query == debouncedQuery then
			return
		end

		local flag = false
		local thread = task.delay(defineFastInt / 1000, function()
			if not flag then
				setDebouncedQuery(query)
			end
		end)
		return function()
			flag = true
			pcall(task.cancel, thread)
		end
	end, { debouncedQuery, query })

	local reset = React.useCallback(function()
		setQuery("")
		setDebouncedQuery("")
	end, {})

	return {
		debouncedQuery = debouncedQuery,
		query = query,
		reset = reset,
		setQuery = setQuery,
	}
end

return usePeoplePickerSearch