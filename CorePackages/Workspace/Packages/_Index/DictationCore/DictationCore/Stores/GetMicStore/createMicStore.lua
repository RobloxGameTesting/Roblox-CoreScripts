local DictationCore = script:FindFirstAncestor("DictationCore")
local parent = DictationCore.Parent

local Signals = require(parent.Signals)

local function createMicStore()
	local signal, fn = Signals.createSignal(nil)

	local v
	local count = 0

	local function createHolderId()
		count += 1
		return count
	end

	local function hold(p: number, callback): boolean
		local result = signal(false)
		if result ~= nil and result ~= p then
			return false
		end
		v = callback
		if result == nil then
			fn(p)
		end
		return true
	end

	local function steal(p: number, callback)
		local result = signal(false)
		local fn2 = v
		v = callback
		if result == p then
			return
		end

		fn(p)
		if result ~= nil and fn2 ~= nil then
			fn2()
		end
	end

	local function drop(p: number)
		if signal(false) ~= p then
			return
		end
		v = nil
		fn(nil)
	end

	local function reset()
		v = nil
		fn(nil)
	end

	return {
		getHolderId = signal,
		createHolderId = createHolderId,
		hold = hold,
		steal = steal,
		drop = drop,
		reset = reset,
	}
end

return createMicStore