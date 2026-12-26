local Package = script.Parent.Parent
local Promise = require(Package.Promise)
local parseSubscriptionError = require(Package.Utils.parseSubscriptionError)

local function performSubscriptionPurchase(player, p, p2)
	return player.performSubscriptionPurchase(p, p2):catch(function(err)
		return Promise.reject(parseSubscriptionError(err))
	end)
end

return performSubscriptionPurchase