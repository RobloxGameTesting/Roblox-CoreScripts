local Package = script.Parent.Parent

local dependencies = require(Package.dependencies)
local utils = Package.utils
local kind = require(Package.type)
local toastNotificationHelper = require(utils.toastNotificationHelper)
local getNearestWholeNumber = toastNotificationHelper.getNearestWholeNumber
local calculateTimeRemaining = toastNotificationHelper.calculateTimeRemaining

local LuauPolyfill = dependencies.LuauPolyfill
local React = dependencies.React

local clearInterval = LuauPolyfill.clearInterval
local setInterval = LuauPolyfill.setInterval

local function useTimeRemainingMap(items, p)
	local _, setState = React.useState(0)
	local clampedNearestWholeNumbers = {}
	local flag = true

	for k, item in pairs(items) do
		local nearestWholeNumber = getNearestWholeNumber(
			calculateTimeRemaining(item, p.notificationReceivedTimestampMs, p.displayTimestampMs) / 1000
		)

		if nearestWholeNumber > 0 then
			flag = false
		end

		clampedNearestWholeNumbers[k] = math.max(0, nearestWholeNumber)
	end

	React.useEffect(function()
		local result
		if not flag then
			result = setInterval(function()
				setState(os.clock())
			end, 100)
		end

		return function()
			if result then
				clearInterval(result)
			end
		end
	end, { flag, setState })

	return clampedNearestWholeNumbers
end

return useTimeRemainingMap