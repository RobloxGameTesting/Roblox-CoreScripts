local AppStorageService = game:GetService("AppStorageService")

local dailyCount = game:DefineFastInt("IAFlyoutTooltipMaxShownCount", 5)
local defineFastInt = game:DefineFastInt("IAFlyoutDailyTooltipMaxShownCount", 3)

local class = {}

class.__index = class

local function isSameDate(time: number, time2: number): boolean -- 1 equivalent call inferred from this helper
	local result = os.date("*t", time)
	local result2 = os.date("*t", time2)
	return result.year == result2.year and result.month == result2.month and result.day == result2.day
end

local function readStorage(): (number, number, number?)
	local success, result = pcall(function()
		return AppStorageService:GetItem("IAFlyoutEntryPointTooltip")
	end)
	if success and result then
		if result == "FLYOUT_OPENED" then
			return 0, 0, 0
		elseif string.find(result, ",") then
			local match, match2, match3 = string.match(result, "(%d+),(%d+),(%d+)")
			local v = tonumber(match) or 0
			local v2 = tonumber(match2) or 0
			local number = tonumber(match3)

			if number then
				return v, v2, number
			end
		end
	end
	return 0, 0, 0
end

function class.new()
	return setmetatable({
		_hasChecked = false,
		_dailyCount = 0,
		_totalCount = 0,
		_getTime = function(): number
			return os.time()
		end,
	}, class)
end

function class:setTimeProvider(getTime)
	self._getTime = getTime
end

function class:flyoutSidePanelOpened()
	if self._dailyCount < dailyCount then
		self._dailyCount = dailyCount
		local time = self:_getTime()
		local text = string.format("%d,%d,%d", time, self._dailyCount, self._totalCount)
		AppStorageService:SetItem("IAFlyoutEntryPointTooltip", text)
		AppStorageService:Flush()
	end
end

function class:getTooltipCount()
	return self._totalCount
end

function class:tooltipSeenTimeHelper(storage: number): boolean
	if not isSameDate(self:_getTime(), storage) then -- inferred equivalent call
		self._dailyCount = 0
	end

	return self._dailyCount < defineFastInt and self._totalCount < dailyCount
end

function class:updateTooltipAppStorageValue()
	self._dailyCount += 1
	self._totalCount += 1
	local time = self:_getTime()
	local text = string.format("%d,%d,%d", time, self._dailyCount, self._totalCount)
	AppStorageService:SetItem("IAFlyoutEntryPointTooltip", text)
	AppStorageService:Flush()
end

function class:isTooltipActive(): boolean
	if self._hasChecked then
		return false
	end
	self._hasChecked = true

	local storage, dailyCount2, totalCount = readStorage()
	self._dailyCount = dailyCount2
	self._totalCount = totalCount
	if self._dailyCount >= dailyCount or self._totalCount >= dailyCount then
		return false
	elseif self:tooltipSeenTimeHelper(storage) then
		self:updateTooltipAppStorageValue()
		return true
	end
	return false
end

return class.new()