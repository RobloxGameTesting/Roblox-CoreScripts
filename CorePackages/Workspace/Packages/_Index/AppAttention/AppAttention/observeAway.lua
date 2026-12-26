local AppAttention = script:FindFirstAncestor("AppAttention")
local parent = AppAttention.Parent
local Signals = require(parent.Signals)

local function observeAway(callback, p)
	local lastValue = callback(false)
	return Signals.createEffect(function(p2)
		local result = callback(p2)
		if result == lastValue then
			return
		end
		lastValue = result
		if result then
			p.onLeave()
		else
			p.onReturn()
		end
	end)
end

return observeAway