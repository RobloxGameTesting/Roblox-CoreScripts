local CurrencyTransfers = script:FindFirstAncestor("CurrencyTransfers")
local parent = CurrencyTransfers.Parent

local Promise = require(parent.Promise)
local getBalanceRequest = require(CurrencyTransfers.NetworkRequests.getBalanceRequest)

local function getBalanceAfterPurchaseWebview(player, p)
	local refetchDelaySeconds =
		if player and player.refetchDelaySeconds ~= nil then player.refetchDelaySeconds else 0.45

	return getBalanceRequest(nil, p):andThen(function(p2: number)
		if refetchDelaySeconds <= 0 then
			return p2
		end
		return Promise.delay(refetchDelaySeconds):andThen(function()
			return getBalanceRequest(nil, p)
				:andThen(function(x: number)
					return math.max(p2, x)
				end)
				:catch(function()
					return p2
				end)
		end)
	end)
end

return getBalanceAfterPurchaseWebview