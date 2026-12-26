local AuthCommon = script:FindFirstAncestor("AuthCommon")
local AppStorageUtilities = require(AuthCommon.Utils.AppStorageUtilities)
local PreviousAccountEntry = require(AuthCommon.Utils.PreviousAccountEntry)
local User = require(AuthCommon.Thunks.User)
local parent = AuthCommon.Parent
local Cryo = require(parent.Cryo)
local prunePreviousAccountsList = require(AuthCommon.Utils.prunePreviousAccountsList)

local function recordSignOut(data, flag: boolean?)
	local v
	local showInAccountPicker = flag or true
	if data then
		v = {
			userId = data.user_id,
			username = data.username,
			displayName = data.display_name,
		}
	else
		local user = User.fromLocalStorage()
		if user == nil or user.userId == -1 then
			return
		end
		if user.username == nil or user.username == "" then
			return
		end
		v = user
	end

	local previousAccountsList = AppStorageUtilities.getPreviousAccountsList()
	local userId = tostring(v.userId)
	local previousAccount = previousAccountsList[userId]
	local v2

	if previousAccount then
		local joined = Cryo.Dictionary.join(previousAccount, {
			userId = userId,
			username = v.username,
			displayName = if v.displayName and v.displayName ~= "nil" then v.displayName else "",
			signOutTimestamp = os.time(),
			showInAccountPicker = showInAccountPicker,
		})
		previousAccountsList[userId] = joined
	else
		local previousAccount2 = {
			userId = userId,
			username = v.username,
			userIdentifier = v.username,
			loginMethod = nil,
			signInTimestamp = nil,
			displayName = if v.displayName and v.displayName ~= "nil" then v.displayName else "",
			signOutTimestamp = os.time(),
			showInAccountPicker = showInAccountPicker,
		}
		previousAccountsList[userId] = previousAccount2
	end
	AppStorageUtilities.setPreviousAccountsList(previousAccountsList)
	prunePreviousAccountsList()
	v2 = true
	return v2
end

return recordSignOut