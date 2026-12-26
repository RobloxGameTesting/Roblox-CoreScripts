local AppStorageService = game:GetService("AppStorageService")

local parent = script.Parent.Parent
local parent2 = parent.Parent

local RoactUtils = require(parent2.RoactUtils)

local Constants = require(parent.Constants)

local useSelector = RoactUtils.Hooks.RoactRodux.useSelector

local function fn()
	pcall(function()
		AppStorageService:SetItem(
			Constants.LastFlashOccurrenceTsLocalStorageKey,
			tostring(DateTime.now().UnixTimestampMillis)
		)
		AppStorageService:Flush()
	end)
end

return function(p)
	local v = p or AppStorageService

	local result = useSelector(function(byRoduxKey)
		return byRoduxKey[Constants.RoduxKey].IsOverlayFlashActive
	end)

	if not result then
		return false, fn
	end

	local success, result2 = pcall(function()
		return v:GetItem(Constants.LastFlashOccurrenceTsLocalStorageKey)
	end)

	if not success then
		return false, fn
	end

	local number = tonumber(result2)

	if number == nil then
		return false, fn
	end

	assert(number ~= nil, "lastFlashOccurrenceTs cannot be nil")

	if DateTime.now().UnixTimestampMillis - number < 500 then
		return false, fn
	end

	return true, fn
end