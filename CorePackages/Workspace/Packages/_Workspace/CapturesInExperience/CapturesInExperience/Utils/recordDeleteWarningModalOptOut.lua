local AppStorageService = game:GetService("AppStorageService")
local Players = game:GetService("Players")

local Package = script.Parent.Parent
local parent = Package.Parent

local Dash = require(parent.Dash)

local Constants = require(Package.Constants)
local EventNames = require(Package.Analytics.EventNames)
local getLocalUserId = require(Package.Utils.getLocalUserId)
local getUserIdsFromString = require(Package.Utils.getUserIdsFromString)

return function(p)
	local success, result = pcall(function()
		return AppStorageService:GetItem(Constants.DeleteWarningModalOptOutStorageKey)
	end)

	if not success then
		return
	end

	local userIds = getUserIdsFromString(result)
	userIds[getLocalUserId(Players) or ""] = true

	local text = table.concat(Dash.keys(userIds), ",")

	local success2 = pcall(function()
		AppStorageService:SetItem(Constants.DeleteWarningModalOptOutStorageKey, text)
		AppStorageService:Flush()
	end)

	if not success2 then
		return
	end

	p.fireEvent(EventNames.CapturesDeleteWarningModalOptedOut)
end