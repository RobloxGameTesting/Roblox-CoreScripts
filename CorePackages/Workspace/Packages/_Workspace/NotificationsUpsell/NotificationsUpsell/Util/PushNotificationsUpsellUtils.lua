local NotificationsUpsellConstants = require(script.Parent.Parent.NotificationsUpsellConstants)

local PushNotificationsUpsellUtils = {}

function PushNotificationsUpsellUtils.getPushUpsellPromptedCount(object, p: string): number?
	local success, result = pcall(function()
		return object:GetItem(p)
	end)

	if success then
		local number = tonumber(result)
		if number ~= nil then
			return number
		end

		return 0
	end

	return -1
end

function PushNotificationsUpsellUtils.getPushSysUpsellPromptTimestamp(object): number?
	local success, result = pcall(function()
		return object:GetItem(NotificationsUpsellConstants.LocalStorageKeys.SysPromptShownTimestamp)
	end)

	if success then
		local number = tonumber(result)
		if number ~= nil then
			return number
		end

		return 0
	end

	return -1
end

function PushNotificationsUpsellUtils.getPushEduUpsellResponseTimestamp(object): number?
	local success, result = pcall(function()
		return object:GetItem(NotificationsUpsellConstants.LocalStorageKeys.EduPromptResponseTimestamp)
	end)

	if success then
		local number = tonumber(result)
		if number ~= nil then
			return number
		end

		return 0
	end

	return -1
end

function PushNotificationsUpsellUtils.incrementPushUpsellPromptedCount(object, p: string)
	local success, result = pcall(function()
		return object:GetItem(p)
	end)

	if success then
		local v = tonumber(result) or 0
		pcall(function()
			object:SetItem(p, tostring(v + 1))
			object:Flush()
		end)
	end
end

function PushNotificationsUpsellUtils.setPushSysUpsellPromptTimestamp(object, pushSysUpsellPromptTimestamp: number)
	pcall(function()
		object:SetItem(
			NotificationsUpsellConstants.LocalStorageKeys.SysPromptShownTimestamp,
			tostring(pushSysUpsellPromptTimestamp)
		)
		object:Flush()
	end)
end

function PushNotificationsUpsellUtils.setPushEduUpsellResponseTimestamp(object, pushEduUpsellResponseTimestamp: number)
	pcall(function()
		object:SetItem(
			NotificationsUpsellConstants.LocalStorageKeys.EduPromptResponseTimestamp,
			tostring(pushEduUpsellResponseTimestamp)
		)
		object:Flush()
	end)
end

function PushNotificationsUpsellUtils.setPushEduUpsellResponse(object, pushEduUpsellResponse: string)
	pcall(function()
		object:SetItem(NotificationsUpsellConstants.LocalStorageKeys.EduPromptResponse, pushEduUpsellResponse)
		object:Flush()
	end)
end

return PushNotificationsUpsellUtils