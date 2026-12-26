local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")

local Network = require(PurchasePrompt.Services.Network)
local VIPServerRenamed = require(PurchasePrompt.Actions.VIPServerRenamed)
local Thunk = require(PurchasePrompt.Thunk)
local types = require(PurchasePrompt.types)
local updateVIPServerConfiguration = require(PurchasePrompt.Network.updateVIPServerConfiguration)

local list = { Network }

local function saveVIPServerConfiguration(p)
	return Thunk.new(script.Name, list, function(object, p2)
		local vipServerId = object:getState().promptRequest.vipServerId
		return updateVIPServerConfiguration(p2[Network], vipServerId, p):andThen(
			function(p: string?)
				if p ~= nil then
					object:dispatch(VIPServerRenamed(p))
				end
			end
		)
	end)
end

return saveVIPServerConfiguration