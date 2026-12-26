local AuthCommon = script:FindFirstAncestor("AuthCommon")
local AppStorageUtilities = require(AuthCommon.Utils.AppStorageUtilities)
local PreviousAccountEntry = require(AuthCommon.Utils.PreviousAccountEntry)
local parent = AuthCommon.Parent
local Cryo = require(parent.Cryo)

local GetFFlagShowInvoluntarilySignedOutAccounts = require(parent.SharedFlags).GetFFlagShowInvoluntarilySignedOutAccounts
local FFlagFixPreviousAccountsListEntries = require(parent.SharedFlags).FFlagFixPreviousAccountsListEntries

local function subarray(list, start, limit) -- 1 equivalent call inferred from this helper
	local result = {}
	for i = start, limit do
		table.insert(result, list[i])
	end
	return result
end

local function getSignedOutAccounts(p: number, byUserId, flag: boolean?)
	local previousAccountsList = AppStorageUtilities.getPreviousAccountsList()
	local fFlagShowInvoluntarilySignedOutAccounts = GetFFlagShowInvoluntarilySignedOutAccounts()

	local values = Cryo.Dictionary.values(previousAccountsList)
	values = Cryo.List.filter(values, function(value)
		if FFlagFixPreviousAccountsListEntries then
			local userId = value.userId
			if userId == nil or userId == "" then
				return false
			end
		end
		if not fFlagShowInvoluntarilySignedOutAccounts then
			return value.signOutTimestamp
		end
		local flag2 = byUserId ~= nil and value.userId ~= nil and byUserId[value.userId] == true
		local flag3 = flag == true and value.showInAccountPicker == false
		return not flag2 and not flag3
	end)

	local sorted = if fFlagShowInvoluntarilySignedOutAccounts
		then Cryo.List.sort(values, function(a, b)
			return (a.signOutTimestamp or a.signInTimestamp or 0) > (b.signOutTimestamp or b.signInTimestamp or 0)
		end)
		else Cryo.List.sort(values, function(a, b)
			return a.signOutTimestamp > b.signOutTimestamp
		end)

	if sorted then
		return subarray(sorted, 1, math.min(p, #sorted)) -- inferred equivalent call
	end
	return {}
end

return getSignedOutAccounts