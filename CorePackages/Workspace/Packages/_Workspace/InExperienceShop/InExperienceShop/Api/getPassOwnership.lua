local MarketplaceService = game:GetService("MarketplaceService")

local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local Promise = require(parent.Promise)
local Types = require(InExperienceShop.Types)

local function getPassOwnership(player, p: number)
	return Promise.new(function(resolve, reject)
		task.spawn(function()
			local success, result = pcall(function()
				return MarketplaceService:GetPassOwnershipAsync(player, p)
			end)
			if not success then
				reject(tostring(result))
				return
			end
			local v
			if typeof(result) == "table" then
				v = {
					Owned = result.Owned == true,
					Active = result.Active == true,
					StartTime = result.StartTime,
					EndTime = result.EndTime,
				}
			end

			resolve(v)
		end)
	end)
end

return { getPassOwnership = getPassOwnership }