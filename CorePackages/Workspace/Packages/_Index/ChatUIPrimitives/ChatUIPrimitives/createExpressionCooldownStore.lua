local ChatUIPrimitives = script:FindFirstAncestor("ChatUIPrimitives")
local parent = ChatUIPrimitives.Parent
local Signals = require(parent.Signals)

local createSignal = Signals.createSignal

local function createExpressionCooldownStore()
	local signal, fn = createSignal({})

	local function getCooldownEndsAt(key: string) -- 1 equivalent call inferred from this helper
		return signal(false)[key]
	end

	local function setDeadline(key: string, deadline: number?) -- 3 equivalent calls inferred from this helper
		local clone = table.clone(signal(false))
		if deadline == nil then
			clone[key] = nil
		else
			clone[key] = deadline
		end
		fn(clone)
	end

	local function startCooldown(p: string, deadline: number)
		setDeadline(p, deadline) -- inferred equivalent call
		task.delay(math.max(0, deadline - os.clock()), function()
			if getCooldownEndsAt(p) == deadline then -- inferred equivalent call
				setDeadline(p) -- inferred equivalent call
			end
		end)
	end

	local function clearCooldown(p: string)
		setDeadline(p) -- inferred equivalent call
	end

	local function _resetForTesting()
		fn({})
	end

	return {
		getCooldownEndsAtByKey = signal,
		getCooldownEndsAt = getCooldownEndsAt,
		startCooldown = startCooldown,
		clearCooldown = clearCooldown,
		_resetForTesting = _resetForTesting,
	}
end

return createExpressionCooldownStore