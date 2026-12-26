local AuthCommon = script:FindFirstAncestor("AuthCommon")
local AppStorageUtilities = require(AuthCommon.Utils.AppStorageUtilities)
local PreviousAccountEntry = require(AuthCommon.Utils.PreviousAccountEntry)
local prunePreviousAccountsList = require(AuthCommon.Utils.prunePreviousAccountsList)
local parent = AuthCommon.Parent
local Cryo = require(parent.Cryo)
local FFlagFixPreviousAccountsListEntries = require(parent.SharedFlags).FFlagFixPreviousAccountsListEntries

local function ensureLoginEntry(userId: string, p): boolean
	if userId == nil or userId == "" or userId == "0" or userId == "-1" then
		return false
	end
	if p.username == nil or p.username == "" then
		return false
	end

	local displayName = if p.displayName and p.displayName ~= "nil" then p.displayName else nil

	local previousAccountsList = AppStorageUtilities.getPreviousAccountsList()
	local previousAccount = previousAccountsList[userId]
	if previousAccount then
		local state = {
			username = p.username,
			displayName = displayName,
		}
		if FFlagFixPreviousAccountsListEntries then
			state.userId = userId
		end

		previousAccountsList[userId] = Cryo.Dictionary.join(previousAccount, state)
		AppStorageUtilities.setPreviousAccountsList(previousAccountsList)
		return true
	end

	local previousAccount2 = {
		userId = userId,
		userIdentifier = p.username,
		username = p.username,
		displayName = displayName,
		signInTimestamp = os.time(),
		showInAccountPicker = true,
	}
	previousAccountsList[userId] = previousAccount2
	AppStorageUtilities.setPreviousAccountsList(previousAccountsList)
	prunePreviousAccountsList()
	return true
end

return ensureLoginEntry