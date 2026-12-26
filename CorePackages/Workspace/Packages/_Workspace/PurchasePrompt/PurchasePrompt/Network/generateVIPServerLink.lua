local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")

local PurchaseError = require(PurchasePrompt.Enums.PurchaseError)
local Promise = require(PurchasePrompt.Promise)

local function generateVIPServerLink(p, p2: number)
	return p.updateVIPServer(p2, { newJoinCode = true }):andThen(function(p)
		if type(p) ~= "table" or type(p.link) ~= "string" then
			return Promise.reject(PurchaseError.UnknownFailure)
		end

		return p.link
	end)
end

return generateVIPServerLink