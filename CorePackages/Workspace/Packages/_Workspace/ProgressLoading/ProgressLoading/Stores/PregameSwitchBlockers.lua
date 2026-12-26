local ProgressLoading = script:FindFirstAncestor("ProgressLoading")
local parent = ProgressLoading.Parent

local Signals = require(parent.Signals)
local getIsPregameLoading = require(script.Parent.getIsPregameLoading)

local signal, fn = Signals.createSignal({})

local computed = Signals.createComputed(function(p)
	return next(signal(p)) ~= nil
end)

local function noop() end

local function block(key: string)
	if not getIsPregameLoading(false) then
		warn(`PregameSwitchBlockers: {key} tried to block the switch to the game outside a pre-game load; ignored`)
		return noop
	end
	local v = {}
	local clone = table.clone(signal(false))
	clone[key] = v
	fn(clone)
	return function()
		local result = signal(false)
		if result[key] == v then
			local clone = table.clone(result)
			clone[key] = nil
			fn(clone)
		end
	end
end

local function clear()
	if next(signal(false)) ~= nil then
		fn({})
	end
end

return {
	block = block,
	clear = clear,
	getIsBlocked = computed,
}