local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local Signals = require(parent.Signals)

local function createRootedNavigationStore()
	local signal, fn = Signals.createSignal(false)
	local count = 0
	local v

	local function cancelNavigation() -- 1 equivalent call inferred from this helper
		v = nil
		fn(false)
	end

	return {
		getIsNavigationPending = signal,
		beginNavigation = function()
			count += 1
			v = count
			fn(true)
			return count
		end,
		completeNavigation = function(p: number?)
			if signal(false) and p == v then
				cancelNavigation() -- inferred equivalent call
			end
		end,
		cancelNavigation = cancelNavigation,
		reset = cancelNavigation,
	}
end

return createRootedNavigationStore