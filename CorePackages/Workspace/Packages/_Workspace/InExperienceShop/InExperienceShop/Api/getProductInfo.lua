local MarketplaceService = game:GetService("MarketplaceService")

local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local Promise = require(parent.Promise)
local Errors = require(script.Parent.Errors)
local ShopDebugLogger = require(InExperienceShop.Internal.ShopDebugLogger)

local function getProductInfo(p: number, p2)
	return Promise.new(function(resolve, reject)
		task.spawn(function()
			ShopDebugLogger.logLazy(function()
				return "getProductInfo: call id=" .. p .. " infoType=" .. tostring(p2)
			end)
			local result = ShopDebugLogger.startTimer()
			local success, result2 = pcall(function()
				return MarketplaceService:GetProductInfoAsync(p, p2)
			end)
			if success then
				ShopDebugLogger.logElapsedLazy(function()
					return "getProductInfo: success id=" .. p
				end, result)
				resolve(result2)
			else
				ShopDebugLogger.logElapsedLazy(function()
					return "getProductInfo: error id=" .. p
				end, result)
				ShopDebugLogger.logLazy(function()
					return "getProductInfo: error detail=" .. tostring(result2)
				end)
				reject(Errors.engineError("getProductInfo: GetProductInfoAsync raised", result2))
			end
		end)
	end)
end

return getProductInfo