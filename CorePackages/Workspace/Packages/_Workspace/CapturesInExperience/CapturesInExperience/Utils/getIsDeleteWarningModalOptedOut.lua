local AppStorageService = game:GetService("AppStorageService")
local Players = game:GetService("Players")

local Package = script.Parent.Parent

local Constants = require(Package.Constants)
local getLocalUserId = require(Package.Utils.getLocalUserId)
local getUserIdsFromString = require(Package.Utils.getUserIdsFromString)

return function(): boolean
	local success, result = pcall(function()
		return AppStorageService:GetItem(Constants.DeleteWarningModalOptOutStorageKey)
	end)

	if success and result ~= "" and getUserIdsFromString(result)[getLocalUserId(Players) or ""] then
		return true
	end

	return false
end