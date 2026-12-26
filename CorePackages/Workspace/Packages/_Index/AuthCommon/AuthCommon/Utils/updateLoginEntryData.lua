local AuthCommon = script:FindFirstAncestor("AuthCommon")
local AppStorageUtilities = require(AuthCommon.Utils.AppStorageUtilities)
local parent = AuthCommon.Parent
local Cryo = require(parent.Cryo)

local function updateLoginEntryData(key: string, p): boolean
	local previousAccountsList = AppStorageUtilities.getPreviousAccountsList()
	local previousAccount = previousAccountsList[key]
	if previousAccount then
		local joined = Cryo.Dictionary.join(previousAccount, p)
		previousAccountsList[key] = joined
	end
	AppStorageUtilities.setPreviousAccountsList(previousAccountsList)
	return true
end

return updateLoginEntryData