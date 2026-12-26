local GamePlayButton = script:FindFirstAncestor("GamePlayButton")
local parent = GamePlayButton.Parent

local Signals = require(parent.Signals)

local function createStore(callback)
	local signal, fn = Signals.createSignal("")
	local signal2, fn2 = Signals.createSignal(false)
	local v

	local function refresh()
		local success, result, v2 = pcall(function()
			local result = callback()
			if not result or type(result.SetForcedPop) ~= "function" then
				return nil, nil
			end
			return result, result:GetForcedPop()
		end)

		if success and type(v2) == "string" then
			v = result
			fn(v2)
			fn2(true)
		else
			v = nil
			fn2(false)
		end
	end

	local function select(forcedPop: string)
		if not v then
			refresh()
		end
		if not v then
			return false
		end

		local success = pcall(function()
			v:SetForcedPop(forcedPop)
		end)

		refresh()
		return success and signal2(false) and signal(false) == forcedPop
	end

	local function getSnapshot()
		local success, result = pcall(function()
			return v:GetSnapshot()
		end)
		return if success and type(result) == "table" then result else nil
	end

	return {
		getSelection = signal,
		getSupported = signal2,
		refresh = refresh,
		select = select,
		getSnapshot = getSnapshot,
	}
end

return {
	createStore = createStore,
	getStore = Signals.createComputed(function()
		return createStore(function()
			return game:GetService("PopLatencyService")
		end)
	end),
}