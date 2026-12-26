local AuthCommon = script:FindFirstAncestor("AuthCommon")
local LoginResult = require(AuthCommon.Models.LoginResult)
local AppStorageUtilities = require(AuthCommon.Utils.AppStorageUtilities)
local PreviousAccountEntry = require(AuthCommon.Utils.PreviousAccountEntry)
local prunePreviousAccountsList = require(AuthCommon.Utils.prunePreviousAccountsList)
local parent = AuthCommon.Parent
local Cryo = require(parent.Cryo)

local function recordLogin(p, loginMethod: string, p2: string?): boolean
	if p.user.id == nil or p.user.id == "0" then
		return false
	end
	if p.user.name == nil or p.user.name == "" then
		return false
	end
	local previousAccountsList = AppStorageUtilities.getPreviousAccountsList()
	local userIdentifier = p2
	if userIdentifier == nil then
		userIdentifier = p.user.name
	end

	local now = os.time()
	local twoStepData = LoginResult.hasTwoStepData(p)

	if twoStepData then
		now = nil
	end
	local previousAccount = {
		userId = p.user.id,
		userIdentifier = userIdentifier,
		loginMethod = loginMethod,
		username = p.user.name,
		signInTimestamp = now,
		showInAccountPicker = true,
	}

	local previousAccount2 = previousAccountsList[p.user.id]
	if previousAccount2 ~= nil then
		if not twoStepData then
			previousAccount.signOutTimestamp = Cryo.None
		end

		previousAccountsList[p.user.id] = Cryo.Dictionary.join(previousAccount2, previousAccount)
	else
		previousAccountsList[p.user.id] = previousAccount
	end
	AppStorageUtilities.setPreviousAccountsList(previousAccountsList)
	prunePreviousAccountsList()
	return true
end

return recordLogin