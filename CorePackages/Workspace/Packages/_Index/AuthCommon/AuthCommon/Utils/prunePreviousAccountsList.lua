local AuthCommon = script:FindFirstAncestor("AuthCommon")
local AppStorageUtilities = require(AuthCommon.Utils.AppStorageUtilities)
local parent = AuthCommon.Parent
local Cryo = require(parent.Cryo)
local defineFastInt = game:DefineFastInt("DefaultMaxPruneAccounts", 50)
local PreviousAccountEntry = require(AuthCommon.Utils.PreviousAccountEntry)

local function prunePreviousAccountsList(): boolean
	local previousAccountsList = AppStorageUtilities.getPreviousAccountsList()
	local values = Cryo.Dictionary.values(previousAccountsList)
	local filtered = Cryo.List.filter(values, function(value)
		return value.signOutTimestamp == nil
	end)
	local filtered2 = Cryo.List.filter(values, function(value)
		return value.signOutTimestamp ~= nil
	end)

	if #filtered2 <= defineFastInt then
		return true
	end

	filtered2 = Cryo.List.sort(filtered2, function(a, b)
		return a.signOutTimestamp > b.signOutTimestamp
	end)
	local previousAccountsList2 = {}
	local count = 0

	for _, previousAccount in ipairs(filtered2) do
		if count >= defineFastInt then
			break
		end
		if previousAccount.userId then
			previousAccountsList2[previousAccount.userId] = previousAccount
		end
		count += 1
	end

	for _, previousAccount in ipairs(filtered) do
		if previousAccount.userId then
			previousAccountsList2[previousAccount.userId] = previousAccount
		end
	end
	AppStorageUtilities.setPreviousAccountsList(previousAccountsList2)
	return true
end

return prunePreviousAccountsList