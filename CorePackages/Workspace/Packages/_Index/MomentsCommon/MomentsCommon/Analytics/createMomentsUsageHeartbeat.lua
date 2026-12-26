local MomentsCommon = script:FindFirstAncestor("MomentsCommon")

local createMomentsSessionHeartbeat = require(script.Parent.createMomentsSessionHeartbeat)
local FIntMomentsUsageMinCreditedGapSec = require(MomentsCommon.Flags.FIntMomentsUsageMinCreditedGapSec)

local function createMomentsUsageHeartbeat(p: number, callback, callback2, p2, callback3)
	local fn = callback3 or os.clock
	local result

	local function send() -- 2 equivalent calls inferred from this helper
		result = fn()
		callback()
	end

	local function sendEdge() -- 1 equivalent call inferred from this helper
		if result == nil or fn() - result >= FIntMomentsUsageMinCreditedGapSec then
			send() -- inferred equivalent call
		end
	end

	local momentsSessionHeartbeat = createMomentsSessionHeartbeat(p, function(_: string)
		send() -- inferred equivalent call
	end, p2)

	local v = false
	local v2 = true
	local v3 = false
	local lastValue = false
	local lastValue2 = false

	local function reconcile()
		local v4 = v and v2
		local v5 = v4 and not v3
		local flag = v5 ~= lastValue2
		local flag2 = v4 ~= lastValue

		lastValue2 = v5
		lastValue = v4
		if flag then
			if v5 then
				momentsSessionHeartbeat.start("watch_tab")
			else
				momentsSessionHeartbeat.stop()
			end
			sendEdge() -- inferred equivalent call
		end
		if flag2 and callback2 ~= nil then
			callback2(v4)
		end
	end

	return {
		setTabFocused = function(tabFocused: boolean)
			v = tabFocused
			reconcile()
		end,
		setForegrounded = function(foregrounded: boolean)
			v2 = foregrounded
			reconcile()
		end,
		setSuspended = function(suspended: boolean)
			v3 = suspended
			reconcile()
		end,
		getIsWatching = function()
			return lastValue
		end,
		stop = function()
			v = false
			reconcile()
		end,
	}
end

return createMomentsUsageHeartbeat