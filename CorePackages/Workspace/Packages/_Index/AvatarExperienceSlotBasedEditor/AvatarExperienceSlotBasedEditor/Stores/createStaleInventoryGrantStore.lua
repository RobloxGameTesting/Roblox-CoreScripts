local AvatarExperienceSlotBasedEditor = script:FindFirstAncestor("AvatarExperienceSlotBasedEditor")
local parent = AvatarExperienceSlotBasedEditor.Parent

local Cryo = require(parent.Cryo)
local Signals = require(parent.Signals)

local function createStaleInventoryGrantStore()
	local signal, fn = Signals.createSignal({})

	local clones = {}

	local function isSearchUuidStale(key: string): boolean -- 2 equivalent calls inferred from this helper
		return signal(false)[key] == true
	end

	local function getRemovedItemIds(key: string)
		return clones[key]
	end

	local function markSearchUuidStale(key: string, items)
		if items then
			local clone = clones[key]
			if clone then
				for _, item in items do
					if not Cryo.List.find(clone, item) then
						clone[#clone + 1] = item
					end
				end
			else
				clones[key] = table.clone(items)
			end
		end

		if isSearchUuidStale(key) then -- inferred equivalent call
			return
		end

		fn(Cryo.Dictionary.join(signal(false), { [key] = true }))
	end

	local function clearSearchUuidStale(key: string)
		clones[key] = nil
		if not isSearchUuidStale(key) then -- inferred equivalent call
			return
		end
		fn(Cryo.Dictionary.join(signal(false), { [key] = Cryo.None }))
	end

	return {
		getStaleSearchUuids = signal,
		getRemovedItemIds = getRemovedItemIds,
		isSearchUuidStale = isSearchUuidStale,
		markSearchUuidStale = markSearchUuidStale,
		clearSearchUuidStale = clearSearchUuidStale,
	}
end

return createStaleInventoryGrantStore