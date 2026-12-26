local CancelSubscriptionApp = script:FindFirstAncestor("CancelSubscriptionApp")
local parent = CancelSubscriptionApp.Parent
local Promise = require(parent.Promise)
local MarketplaceService = game:GetService("MarketplaceService")

local function getUserSubscriptionDetails(_, userId)
	return Promise.new(function(resolve, reject)
		local success, result = pcall(function()
			return MarketplaceService:GetUserSubscriptionDetailsInternalAsync(userId)
		end)
		if success then
			resolve(result)
		else
			reject(result)
		end
	end)
end

return getUserSubscriptionDetails