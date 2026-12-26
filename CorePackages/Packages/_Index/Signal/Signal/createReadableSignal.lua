-- 2 of 2 functions are the same as in Signal 1.0.0 (Roblox/signal-lua, MIT) and take their names from there

local createSignal = require(script.Parent.createSignal)

local function createReadableSignal(initialValue)
	local innerSignal, innerFire = createSignal()

	local lastValue = initialValue

	local function subscribe(_, callback)
		return innerSignal:subscribe(callback)
	end

	local function getValue(_)
		return lastValue
	end

	local function fire(p)
		lastValue = p
		innerFire(p)
	end

	return {
		subscribe = subscribe,
		getValue = getValue,
	}, fire
end

return createReadableSignal