local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local Promise = require(parent.Promise)
local getProductInfo = require(script.Parent.getProductInfo)
local ShopDebugLogger = require(InExperienceShop.Internal.ShopDebugLogger)

local function multiGetProductInfo(requests)
	ShopDebugLogger.logLazy(function()
		return "multiGetProductInfo: start batchSize=" .. #requests
	end)
	local result = ShopDebugLogger.startTimer()
	local list = table.create(#requests)
	for i, request in ipairs(requests) do
		list[i] = getProductInfo(request.id, request.infoType)
			:andThen(function(value)
				return { request = request, ok = true, value = value }
			end)
			:catch(function(err)
				return { request = request, ok = false, err = err }
			end)
	end
	return ShopDebugLogger.tracePromise(Promise.all(list), {
		onSuccess = function(list)
			local count = 0
			local count2 = 0
			for _, item in ipairs(list) do
				if item.ok then
					count += 1
				else
					count2 += 1
				end
			end
			ShopDebugLogger.logElapsedLazy(function()
				return "multiGetProductInfo: done succeeded=" .. count .. " failed=" .. count2
			end, result)
		end,
	})
end

return multiGetProductInfo