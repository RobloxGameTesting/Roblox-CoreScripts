local MusicPicker = script:FindFirstAncestor("MusicPicker")
local parent = MusicPicker.Parent

local React = require(parent.React)

local MusicPickerTypes = require(MusicPicker.Types.MusicPickerTypes)

local function useMusicPickerViewModel(data)
	local tabs = data.tabs
	local onQueryChanged = data.onQueryChanged
	local onTabChanged = data.onTabChanged

	local initialQuery = data.initialQuery or ""

	local searchText, setSearchText = React.useState(initialQuery)

	local submittedQuery, setSubmittedQuery = React.useState(initialQuery)
	local id = if #tabs > 0 then tabs[1].id else nil
	local activeTabId, setActiveTabId = React.useState(id)

	React.useEffect(function()
		local found = false
		for _, tab in tabs do
			if tab.id == activeTabId then
				found = true
				break
			end
		end
		if not found then
			setActiveTabId(if #tabs > 0 then tabs[1].id else nil)
		end
	end, { tabs, activeTabId })

	local onSearchChanged = React.useCallback(function(kind: string)
		setSearchText(kind)

		if kind == "" then
			setSubmittedQuery("")
			if onQueryChanged ~= nil then
				onQueryChanged("")
			end
		end
	end, { onQueryChanged })

	local onSubmitSearch = React.useCallback(function()
		if searchText == submittedQuery then
			return
		end
		setSubmittedQuery(searchText)
		if onQueryChanged ~= nil then
			onQueryChanged(searchText)
		end
	end, { onQueryChanged, searchText, submittedQuery })

	React.useEffect(function()
		if searchText == "" or searchText == submittedQuery then
			return nil
		end
		local flag = false
		task.delay(0.3, function()
			if flag then
				return
			end
			setSubmittedQuery(searchText)
			if onQueryChanged ~= nil then
				onQueryChanged(searchText)
			end
		end)
		return function()
			flag = true
		end
	end, { searchText, submittedQuery, onQueryChanged })

	local onTabSelected = React.useCallback(function(p: string)
		setActiveTabId(p)
		if onTabChanged ~= nil then
			onTabChanged(p)
		end
	end, { onTabChanged })

	return {
		searchText = searchText,
		submittedQuery = submittedQuery,
		mode = submittedQuery == "" and "tabs" or "search",
		activeTabId = activeTabId,
		onSearchChanged = onSearchChanged,
		onSubmitSearch = onSubmitSearch,
		onTabSelected = onTabSelected,
	}
end

return useMusicPickerViewModel