local Package = script.Parent.Parent

local PurchaseError = require(Package.Enums.PurchaseError)
local Promise = require(Package.Promise)

local FFlagAddPurchaseOptionForProvidingBalance = require(Package.Parent.SharedFlags).FFlagAddPurchaseOptionForProvidingBalance

local function getBalanceInfo(p, p2, direction, flag: boolean?, robux: number?)
	if FFlagAddPurchaseOptionForProvidingBalance and robux ~= nil then
		return Promise.resolve({ robux = robux, hasFailed = false })
	end

	return p.getBalanceInfo()
		:andThen(function(state)
			if p2.isStudio() and not direction then
				state.robux = 2147483647
			end
			state.hasFailed = false
			return Promise.resolve(state)
		end)
		:catch(function(_)
			if flag then
				return Promise.resolve({ robux = 0, hasFailed = true })
			end
			return Promise.reject(PurchaseError.UnknownFailure)
		end)
end

return getBalanceInfo