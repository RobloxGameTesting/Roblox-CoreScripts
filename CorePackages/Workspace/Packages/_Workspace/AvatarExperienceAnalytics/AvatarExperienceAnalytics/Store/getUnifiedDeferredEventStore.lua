local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local Signals = require(parent.Signals)
local createSignal = Signals.createSignal

local function createUnifiedLoggingDeferredEventStore()
	local signal, fn = createSignal(false)
	local valuesByKey = {}

	return {
		isEntered = signal,
		enqueue = function(key, callback)
			local list = valuesByKey[key]
			if not list then
				list = {}
				valuesByKey[key] = list
			end
			table.insert(list, callback)
		end,
		takePending = function(key)
			if key ~= nil then
				local value = valuesByKey[key] or {}
				valuesByKey[key] = nil
				return value
			end

			local result = {}
			for _, value in valuesByKey do
				for _, v in value do
					table.insert(result, v)
				end
			end
			valuesByKey = {}
			return result
		end,
		markEntered = function()
			fn(true)
		end,
		reset = function()
			fn(false)
			valuesByKey = {}
		end,
	}
end

return Signals.createComputed(createUnifiedLoggingDeferredEventStore)