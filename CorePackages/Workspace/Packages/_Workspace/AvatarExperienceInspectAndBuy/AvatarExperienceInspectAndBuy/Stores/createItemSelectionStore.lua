local AvatarExperienceInspectAndBuy = script:FindFirstAncestor("AvatarExperienceInspectAndBuy")
local parent = AvatarExperienceInspectAndBuy.Parent
local Signals = require(parent.Signals)
local AXCommon = require(parent.AXCommon)

local function createItemSelectionStore()
	local signal, fn = Signals.createSignal({})

	local dict = {}

	local function getItemData(key: string)
		if dict[key] == nil then
			dict[key] = Signals.createComputed(function(p)
				local result = signal(p)
				return result[key]
			end)
		end
		return dict[key]
	end

	local function setItemData(key: string, itemData)
		local clone = table.clone(signal(false))
		clone[key] = itemData
		fn(clone)
	end

	local function clearItemData(key: string)
		local clone = table.clone(signal(false))
		clone[key] = nil
		fn(clone)
	end

	local function clearAll()
		fn({})
	end

	return {
		getItemDataMap = signal,
		getItemData = getItemData,
		setItemData = setItemData,
		clearItemData = clearItemData,
		clearAll = clearAll,
	}
end

return createItemSelectionStore