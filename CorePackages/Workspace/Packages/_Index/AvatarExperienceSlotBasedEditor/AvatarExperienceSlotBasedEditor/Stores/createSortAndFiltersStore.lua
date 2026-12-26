local AvatarExperienceSlotBasedEditor = script:FindFirstAncestor("AvatarExperienceSlotBasedEditor")
local parent = AvatarExperienceSlotBasedEditor.Parent

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)

local Signals = require(parent.Signals)

local InventoryFilters = require(script.Parent.Parent.Enums.InventoryFilters)
local InventorySorts = require(script.Parent.Parent.Enums.InventorySorts)

local FFlagAXInventoryDurablesExpiredFilter = AvatarExperienceFlags.FFlagAXInventoryDurablesExpiredFilter
local FFlagAXEnableInventorySearch = AvatarExperienceFlags.FFlagAXEnableInventorySearch

local function getDefaultSortAndFilters()
	if FFlagAXInventoryDurablesExpiredFilter then
		return { filter = InventoryFilters.Active, sort = InventorySorts.Newest }
	end
	return { sort = InventorySorts.Newest }
end

local function createSortAndFiltersStore()
	local signal, fn = Signals.createSignal(getDefaultSortAndFilters())
	local computed = Signals.createComputed(function(p)
		if FFlagAXInventoryDurablesExpiredFilter then
			local result = signal(p)
			local count = 0
			if result.sort ~= InventorySorts.Newest then
				count += 1
			end
			if result.filter ~= InventoryFilters.Active then
				count += 1
			end
			return count
		end
		return if signal(p).sort == InventorySorts.Newest then 0 else 1
	end)

	local function applySortAndFilters(p)
		fn(p)
	end

	local function resetSortAndFilters()
		fn(getDefaultSortAndFilters())
	end

	return {
		getSortAndFilters = signal,
		getFiltersCount = computed,
		applySortAndFilters = applySortAndFilters,
		resetSortAndFilters = if FFlagAXEnableInventorySearch then resetSortAndFilters else nil,
	}
end

return createSortAndFiltersStore