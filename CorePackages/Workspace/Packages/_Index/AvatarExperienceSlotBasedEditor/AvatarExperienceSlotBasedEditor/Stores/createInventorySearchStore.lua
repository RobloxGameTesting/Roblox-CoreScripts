local AvatarExperienceSlotBasedEditor = script:FindFirstAncestor("AvatarExperienceSlotBasedEditor")
local parent = AvatarExperienceSlotBasedEditor.Parent

local Signals = require(parent.Signals)

local function createInventorySearchStore(callback)
	local signal, fn = Signals.createSignal("")
	local computed = Signals.createComputed(function(p)
		return signal(p) ~= ""
	end)

	local function setQuery(query: string) -- 1 equivalent call inferred from this helper
		if callback and query ~= signal(false) then
			callback()
		end
		fn(query)
	end

	local function clearQuery()
		setQuery("") -- inferred equivalent call
	end

	return {
		getQuery = signal,
		getIsSearchActive = computed,
		setQuery = setQuery,
		clearQuery = clearQuery,
	}
end

return createInventorySearchStore