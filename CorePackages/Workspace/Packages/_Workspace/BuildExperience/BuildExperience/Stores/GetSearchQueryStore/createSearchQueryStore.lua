local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local defineFastInt = game:DefineFastInt("MyStatsExperienceSearchDebounceMs", 200)

local function createSearchQueryStore(options)
	local options2 = options or {}
	local debounceMs = options2.debounceMs or defineFastInt
	local schedule = options2.schedule or task.delay
	local cancel = options2.cancel or task.cancel

	local signal, fn = Signals.createSignal("")
	local signal2, fn2 = Signals.createSignal("")
	local signal3, setIsSearchActive = Signals.createSignal(false)

	local computed = Signals.createComputed(function(p)
		return signal3(p) and signal(p) == ""
	end)

	local result

	local function cancelPending() -- 3 equivalent calls inferred from this helper
		if result ~= nil then
			pcall(cancel, result)
			result = nil
		end
	end

	local function setQuery(query: string)
		fn(query)
		cancelPending() -- inferred equivalent call
		if query == signal2() then
			return
		end

		result = schedule(debounceMs / 1000, function()
			result = nil
			fn2(query)
		end)
	end

	local function clear() -- 1 equivalent call inferred from this helper
		cancelPending() -- inferred equivalent call
		fn("")
		fn2("")
	end

	local function beginSearch()
		setIsSearchActive(true)
	end

	local function endSearch()
		clear() -- inferred equivalent call
		setIsSearchActive(false)
	end

	local function endSearchIfEmpty()
		if signal() == "" then
			setIsSearchActive(false)
		end
	end

	local function destroy()
		cancelPending() -- inferred equivalent call
	end

	local function useDraftQuery()
		return SignalsReact.useSignalState(signal)
	end

	local function useDebouncedQuery()
		return SignalsReact.useSignalState(signal2)
	end

	local function useIsSearchActive()
		return SignalsReact.useSignalState(signal3)
	end

	local function useShowEmptyState()
		return SignalsReact.useSignalState(computed)
	end

	return {
		getDraftQuery = signal,
		useDraftQuery = useDraftQuery,
		getDebouncedQuery = signal2,
		useDebouncedQuery = useDebouncedQuery,
		getIsSearchActive = signal3,
		useIsSearchActive = useIsSearchActive,
		getShowEmptyState = computed,
		useShowEmptyState = useShowEmptyState,
		setQuery = setQuery,
		setIsSearchActive = setIsSearchActive,
		beginSearch = beginSearch,
		endSearch = endSearch,
		endSearchIfEmpty = endSearchIfEmpty,
		clear = clear,
		destroy = destroy,
	}
end

return createSearchQueryStore