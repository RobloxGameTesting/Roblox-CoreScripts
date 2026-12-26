local AppStorageService = game:GetService("AppStorageService")
local HttpService = game:GetService("HttpService")

local ServerTriggeredModals = script:FindFirstAncestor("ServerTriggeredModals")
local parent = ServerTriggeredModals.Parent

local SharedFlags = require(parent.SharedFlags)
local FIntEdpGameLeavePromptsRecentInstallWindowDays = SharedFlags.FIntEdpGameLeavePromptsRecentInstallWindowDays
local isAppFirstLaunchTimestampsSupported = require(script.Parent.isAppFirstLaunchTimestampsSupported)

local function readFirstLaunchTimestamp(kind: string)
	local appFirstLaunchTimestamps = AppStorageService:GetItem("AppFirstLaunchTimestamps")
	if typeof(appFirstLaunchTimestamps) ~= "string" or appFirstLaunchTimestamps == "" then
		return nil
	end

	local success, result = pcall(function()
		return HttpService:JSONDecode(appFirstLaunchTimestamps)
	end)
	if not success or type(result) ~= "table" then
		return nil
	end

	local entry = result[kind]
	return if type(entry) == "number" then entry else nil
end

local function isRecentInstall(kind: string?): boolean
	if not isAppFirstLaunchTimestampsSupported() then
		return false
	end

	if kind == nil or kind == "" or kind == "-1" then
		return false
	end

	local firstLaunchTimestamp = readFirstLaunchTimestamp(kind)
	if firstLaunchTimestamp == nil then
		return false
	end

	return FIntEdpGameLeavePromptsRecentInstallWindowDays * 86400 >= DateTime.now().UnixTimestamp - firstLaunchTimestamp
end

return isRecentInstall