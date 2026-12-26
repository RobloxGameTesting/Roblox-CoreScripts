local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Signals = require(parent.Signals)
local GetAppAttentionStore = require(parent.AppAttention.GetAppAttentionStore)

local function createAppActiveDurationTimer(options)
	local options2 = options or {}
	local getIsAway = options2.getIsAway or GetAppAttentionStore(false).getIsAway
	local clock = options2.clock or os.clock
	local sum = 0
	local v
	local isAway = false
	local lastIsVisible = true
	local flag = false

	local function updateActiveTime() -- 3 equivalent calls inferred from this helper
		local result = clock()
		if v ~= nil then
			sum += math.max(0, result - v)
		end
		v = if not flag and not isAway and lastIsVisible then result else nil
	end

	local effect = Signals.createEffect(function(p)
		isAway = getIsAway(p)
		updateActiveTime() -- inferred equivalent call
	end)

	return {
		setIsVisible = function(isVisible: boolean)
			if not flag and lastIsVisible ~= isVisible then
				lastIsVisible = isVisible
				updateActiveTime() -- inferred equivalent call
			end
		end,
		finish = function()
			if not flag then
				flag = true
				effect()
				updateActiveTime() -- inferred equivalent call
			end
			return sum
		end,
	}
end

return createAppActiveDurationTimer