local AuthCommon = script:FindFirstAncestor("AuthCommon")
local AppStorageUtilities = require(AuthCommon.Utils.AppStorageUtilities)
local User = require(AuthCommon.Thunks.User)
local parent = AuthCommon.Parent
local Cryo = require(parent.Cryo)
local FFlagFixPreviousAccountsListEntries = require(parent.SharedFlags).FFlagFixPreviousAccountsListEntries

local function StorePreviousAccountData()
	local user = User.fromLocalStorage()
	if user == nil or user.userId == -1 then
		return
	end
	if user.username == nil or user.username == "" then
		return
	end
	local previousAccountsList = AppStorageUtilities.getPreviousAccountsList()
	local userId = tostring(user.userId)
	local previousAccount = {
		username = user.username,

		displayName = if user.displayName and user.displayName ~= "nil" then user.displayName else "",
		timestamp = os.time(),
	}
	if FFlagFixPreviousAccountsListEntries then
		previousAccount.userId = userId
		previousAccountsList[userId] = Cryo.Dictionary.join(previousAccountsList[userId] or {}, previousAccount)
	else
		previousAccountsList[userId] = previousAccount
	end
	AppStorageUtilities.setPreviousAccountsList(previousAccountsList)
	AppStorageUtilities.flush()
end

return StorePreviousAccountData