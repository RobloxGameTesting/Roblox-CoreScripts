local Package = script.Parent.Parent
local Promise = require(Package.Promise)
local parseSubscriptionError = require(Package.Utils.parseSubscriptionError)

local function getSubscriptionPurchaseInfo(player, p)
	return player.getSubscriptionPurchaseInfo(p):catch(function(err)
		return Promise.reject(parseSubscriptionError(err))
	end)
end

return getSubscriptionPurchaseInfo