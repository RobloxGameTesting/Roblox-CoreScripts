local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")

local Network = require(PurchasePrompt.Services.Network)
local Thunk = require(PurchasePrompt.Thunk)
local networkSearchUsers = require(PurchasePrompt.Network.searchUsers)

local list = { Network }

local function searchUsers(p: string)
	return Thunk.new(script.Name, list, function(_, p2)
		return networkSearchUsers(p2[Network], p)
	end)
end

return searchUsers