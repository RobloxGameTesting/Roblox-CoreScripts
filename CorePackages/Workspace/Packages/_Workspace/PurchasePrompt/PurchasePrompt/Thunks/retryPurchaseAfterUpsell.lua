local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")

local Thunk = require(PurchasePrompt.Thunk)
local dispatchPurchaseForProductPayload = require(PurchasePrompt.Utils.dispatchPurchaseForProductPayload)

local v = {}

local function retryPurchaseAfterUpsell()
	return Thunk.new(script.Name, v, function(object, _)
		local state = object:getState()
		local productPayload = state.productPayload

		local function fn(p)
			object:dispatch(p)
		end

		dispatchPurchaseForProductPayload(fn, productPayload, nil, true)
	end)
end

return retryPurchaseAfterUpsell