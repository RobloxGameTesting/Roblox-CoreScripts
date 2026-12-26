local AuthCommon = script:FindFirstAncestor("AuthCommon")
local parent = AuthCommon.Parent
local AppStorageUtilities = require(AuthCommon.Utils.AppStorageUtilities)
local Cryo = require(parent.Cryo)

local function record2svCompletion(key: string): boolean
	if key == nil or key == "0" then
		return false
	end
	local previousAccountsList = AppStorageUtilities.getPreviousAccountsList()
	local previousAccount = previousAccountsList[key]
	if previousAccount then
		local joined = Cryo.Dictionary.join(previousAccount, { signInTimestamp = os.time() })
		previousAccountsList[key] = joined
		AppStorageUtilities.setPreviousAccountsList(previousAccountsList)
		return true
	end
	return false
end

return record2svCompletion