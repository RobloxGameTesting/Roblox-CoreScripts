local PurchasePrompt = script:FindFirstAncestor("PurchasePrompt")

local PurchaseError = require(PurchasePrompt.Enums.PurchaseError)
local Promise = require(PurchasePrompt.Promise)
local types = require(PurchasePrompt.types)

local function searchUsers(p, p2: string)
	return p.searchUsers(p2):andThen(function(p)
		if type(p) ~= "table" or type(p.data) ~= "table" then
			return Promise.reject(PurchaseError.UnknownFailure)
		end

		local result = {}
		for _, v in p.data do
			table.insert(result, {
				userId = v.id,
				displayName = v.displayName or v.name,
			})
		end
		return result
	end)
end

return searchUsers