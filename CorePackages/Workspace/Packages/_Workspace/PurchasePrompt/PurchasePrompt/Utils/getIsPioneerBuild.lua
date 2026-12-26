local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent

local PioneerInfo = require(parent.PioneerUtils).PioneerInfo

return function()
	return PioneerInfo.isDaveyBazooka()
end