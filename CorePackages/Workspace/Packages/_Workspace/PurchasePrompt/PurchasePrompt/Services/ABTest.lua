local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")
local parent = PurchasePrompt.Parent

local IXPServiceWrapper = require(parent.IxpServiceWrapper).IXPServiceWrapper

local ABTest = {}

function ABTest.new()
	local self = {}

	setmetatable(self, {
		__tostring = function(): string
			return "Service(ABTest)"
		end,
	})

	function self.getLayerData(p)
		return IXPServiceWrapper:GetLayerData(p)
	end

	function self.logUserLayerExposure(p)
		IXPServiceWrapper:LogUserLayerExposure(p)
	end

	return self
end

return ABTest