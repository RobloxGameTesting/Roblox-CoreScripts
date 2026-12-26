local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local React = require(parent.React)

local UserPickerTypes = require(script.Parent.UserPickerTypes)

local defineFastInt = game:DefineFastInt("BuildExperienceUserPickerSearchDebounceMs", 250)

local function trim(text: string) -- 4 equivalent calls inferred from this helper
	return (string.gsub(text, "^%s*(.-)%s*$", "%1"))
end

local function countKeys(items) -- 4 equivalent calls inferred from this helper
	local count = 0
	for _, item in items do
		if item then
			count += 1
		end
	end
	return count
end

local function appendUniqueIds(items, ids)
	local set = {}
	for _, item in items do
		set[item] = true
	end
	local clone = table.clone(items)
	for _, id in ids do
		if not set[id] then
			table.insert(clone, id)
		end
	end
	return clone
end

local function useUserPicker(data)
	local browseIds = data.browseIds
	local browseIsLoading = data.browseIsLoading
	local loadMoreBrowse = data.loadMoreBrowse
	local onSearch = data.onSearch
	local onSubmit = data.onSubmit
	local selectionLimit = data.selectionLimit
	local onSelectionChanged = data.onSelectionChanged
	local excludeUserIds = data.excludeUserIds

	local searchText, setSearchText = React.useState("")
	local state, setState = React.useState({})

	local state2, setState2 = React.useState(nil)
	local state3, setState3 = React.useState(false)
	local state4, setState4 = React.useState({})
	local message, setMessage = React.useState("")
	local isSubmitting, setIsSubmitting = React.useState(false)

	local ref = React.useRef(false)
	local ref2 = React.useRef(0)
	local ref3 = React.useRef(false)
	local flag = trim(searchText) ~= "" -- inferred equivalent call

	React.useEffect(function()
		local trimmed = trim(searchText) -- inferred equivalent call
		if trimmed == "" then
			setState({})
			setState2(nil)
			setState3(false)
			return
		end

		ref2.current += 1
		local current = ref2.current

		setState({})
		setState2(nil)
		setState3(true)
		local thread = task.delay(defineFastInt / 1000, function()
			onSearch(trimmed)
				:andThen(function(p)
					if ref2.current == current then
						setState(p.ids)
						setState2(p.nextCursor)
						setState3(false)
					end
				end)
				:catch(function()
					if ref2.current == current then
						setState({})
						setState2(nil)
						setState3(false)
					end
				end)
		end)

		return function()
			pcall(task.cancel, thread)
		end
	end, { searchText, onSearch })

	local loadMore = React.useCallback(function()
		if flag then
			if ref.current or state2 == nil then
				return
			end
			ref.current = true
			local current = ref2.current
			onSearch(trim(searchText), state2) -- inferred equivalent call
				:andThen(function(p)
					if ref2.current ~= current then
						return
					end
					setState(function(items)
						return appendUniqueIds(items, p.ids)
					end)
					setState2(p.nextCursor)
				end)
				:finally(function()
					ref.current = false
				end)
			return
		end

		loadMoreBrowse()
	end, { flag, state2, searchText, onSearch, loadMoreBrowse })

	local userIds = React.useMemo(function()
		local v = if flag then state else browseIds

		if excludeUserIds == nil then
			return v
		end
		local result = {}
		for _, v2 in v do
			if not excludeUserIds[v2] then
				table.insert(result, v2)
			end
		end
		return result
	end, { flag, state, browseIds, excludeUserIds })

	local selectedCount = countKeys(state4) -- inferred equivalent call

	React.useEffect(function()
		if selectionLimit == nil then
			return
		end
		local selectionLimit2 = selectionLimit
		setState4(function(items)
			if countKeys(items) <= selectionLimit2 then -- inferred equivalent call
				return items
			end
			local result = {}
			local count = 0
			for k, item in items do
				if item and count < selectionLimit2 then
					result[k] = true
					count += 1
				end
			end
			return result
		end)
	end, { selectionLimit })

	React.useEffect(function()
		if not ref3.current then
			ref3.current = true
			return
		end
		if onSelectionChanged ~= nil then
			local keys = {}
			for key, state in state4 do
				if state then
					table.insert(keys, key)
				end
			end
			onSelectionChanged(keys)
		end
	end, { state4, onSelectionChanged })

	local isSelected = React.useCallback(function(key: number)
		return state4[key] == true
	end, { state4 })

	local canSelect = React.useCallback(function(key: number): boolean
		if state4[key] == true then
			return true
		end
		return selectionLimit == nil or countKeys(state4) < selectionLimit -- inferred equivalent call
	end, { state4, selectionLimit })

	local toggleSelected = React.useCallback(function(key: number)
		setState4(function(p)
			local clone = table.clone(p)
			if clone[key] then
				clone[key] = nil
			elseif selectionLimit == nil or countKeys(clone) < selectionLimit then -- inferred equivalent call
				clone[key] = true
			else
				return p
			end
			return clone
		end)
	end, { selectionLimit })

	local submit = React.useCallback(function()
		if isSubmitting then
			return
		end
		local keys = {}
		for key, state in state4 do
			if state then
				table.insert(keys, key)
			end
		end
		if #keys == 0 then
			return
		end
		setIsSubmitting(true)
		onSubmit(keys, if trim(message) ~= "" then message else nil):finally(function() -- inferred equivalent call
			setIsSubmitting(false)
		end)
	end, { isSubmitting, state4, message, onSubmit })

	return {
		searchText = searchText,
		setSearchText = setSearchText,
		userIds = userIds,
		isLoading = if flag then state3 else browseIsLoading,
		loadMore = loadMore,
		selectedCount = selectedCount,
		hasSelection = selectedCount > 0,
		selectionLimit = selectionLimit,
		isSelected = isSelected,
		canSelect = canSelect,
		toggleSelected = toggleSelected,
		message = message,
		setMessage = setMessage,
		isSubmitting = isSubmitting,
		submit = submit,
	}
end

return useUserPicker