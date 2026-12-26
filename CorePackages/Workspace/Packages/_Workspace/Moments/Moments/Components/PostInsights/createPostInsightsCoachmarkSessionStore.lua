local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local Signals = require(parent.Signals)

local function createPostInsightsCoachmarkSessionStore()
	local signal, fn = Signals.createSignal(false)

	return {
		getIsHandled = signal,
		markHandled = function()
			fn(true)
		end,
		reset = function()
			fn(false)
		end,
	}
end

return createPostInsightsCoachmarkSessionStore