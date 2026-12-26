local MarketplaceService = game:GetService("MarketplaceService")
local Players = game:GetService("Players")

local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local Promise = require(parent.Promise)

local function userOwnsGamePass(gamePassId: number)
	return Promise.new(function(resolve, reject)
		task.spawn(function()
			local localPlayer = Players.LocalPlayer
			if localPlayer == nil then
				reject("userOwnsGamePass: no LocalPlayer")
				return
			end
			local success, result = pcall(function()
				return MarketplaceService:UserOwnsGamePassAsync(localPlayer.UserId, gamePassId)
			end)
			if success then
				resolve(result == true)
			else
				reject(tostring(result))
			end
		end)
	end)
end

return userOwnsGamePass