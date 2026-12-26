local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")

local parent = PurchasePrompt.Parent
local PurchasePromptDeps = require(parent.PurchasePromptDeps)
local RoactRodux = PurchasePromptDeps.RoactRodux

local function connectToStore(a, b)
	return function(p)
		local result = RoactRodux.UNSTABLE_connect2(a, b)(p)

		function result.getUnconnected()
			return p
		end

		return result
	end
end

return connectToStore