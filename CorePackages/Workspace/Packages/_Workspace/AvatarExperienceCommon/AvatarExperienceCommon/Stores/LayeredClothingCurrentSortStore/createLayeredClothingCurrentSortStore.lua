local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent

local Cryo = require(parent.Cryo)
local Signals = require(parent.Signals)
local SignalsExperimental = require(parent.SignalsExperimental)
local createSessionScopedSignal = require(parent.SignalsUtils).createSessionScopedSignal

local function createEmptyOrderedList() -- 2 equivalent calls inferred from this helper
	return {}
end

local function createEmptyRemovedList() -- 3 equivalent calls inferred from this helper
	return {}
end

local function alwaysNotifyEquals(_, _): boolean
	return false
end

local function createLayeredClothingCurrentSortStore()
	local sessionScopedSignal, fn = createSessionScopedSignal(createEmptyOrderedList, alwaysNotifyEquals)
	local sessionScopedSignal2, fn2 = createSessionScopedSignal(createEmptyRemovedList)

	local function setCurrentSort(currentSort)
		if currentSort == nil then
			return
		end
		fn(currentSort)
	end

	local function clearCurrentSort()
		SignalsExperimental.batch(function()
			fn(createEmptyOrderedList()) -- inferred equivalent call
			fn2(createEmptyRemovedList()) -- inferred equivalent call
		end)
	end

	local function addRemovedItem(key: string, p: string?)
		local v = sessionScopedSignal2(false) or {}
		fn2(Cryo.Dictionary.join(v, { [key] = p }))
	end

	local function clearRemovedItems()
		fn2(createEmptyRemovedList()) -- inferred equivalent call
	end

	local function reset()
		SignalsExperimental.batch(function()
			fn(createEmptyOrderedList()) -- inferred equivalent call
			fn2(createEmptyRemovedList()) -- inferred equivalent call
		end)
	end

	return {
		getOrderedList = sessionScopedSignal,
		getRemovedList = sessionScopedSignal2,
		setCurrentSort = setCurrentSort,
		clearCurrentSort = clearCurrentSort,
		addRemovedItem = addRemovedItem,
		clearRemovedItems = clearRemovedItems,
		reset = reset,
	}
end

return createLayeredClothingCurrentSortStore