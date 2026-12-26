local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")

local Network = require(PurchasePrompt.Services.Network)
local Thunk = require(PurchasePrompt.Thunk)
local generateVIPServerLink2 = require(PurchasePrompt.Network.generateVIPServerLink)

local list = { Network }

local function generateVIPServerLink()
	return Thunk.new(script.Name, list, function(object, p)
		return generateVIPServerLink2(p[Network], object:getState().promptRequest.vipServerId)
	end)
end

return generateVIPServerLink