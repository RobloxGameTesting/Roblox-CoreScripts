local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local HttpService = game:GetService("HttpService")

local ToastNotificationsProtocol = require(parent.ToastNotificationsProtocol)

local Constants = require(Moments.Constants)

local default = ToastNotificationsProtocol.ToastNotificationProtocol.default

local function readOptionalString(result, key: string) -- 3 equivalent calls inferred from this helper
	local entry = result[key]
	return if type(entry) == "string" and entry ~= "" then entry else nil
end

local function parse(p)
	local lifecycleData = p.lifecycleData
	if type(lifecycleData) ~= "string" or lifecycleData == "" then
		return nil
	end
	local success, result = pcall(function()
		return HttpService:JSONDecode(lifecycleData)
	end)
	if not success or type(result) ~= "table" then
		return nil
	end

	local status

	if result.status == "Success" then
		status = "Success"
	elseif result.status == "Failed" then
		status = "Failed"
	elseif result.status == "Moderated" then
		status = "Moderated"
	else
		return nil
	end
	local correlationId = readOptionalString(result, "correlationId") -- inferred equivalent call
	if correlationId == nil then
		return nil
	end
	return {
		status = status,
		correlationId = correlationId,
		feedItemId = readOptionalString(result, "feedItemId"), -- inferred equivalent call
		reason = readOptionalString(result, "reason"), -- inferred equivalent call
	}
end

local function listen(callback)
	local connection = default:listenToDisplayNotification(function(p)
		if type(p) ~= "table" then
			return
		end

		if p.notificationType == Constants.PostOutcomeToastNotificationType then
			callback(p)
		end
	end)
	return function()
		connection:Disconnect()
	end
end

local function dismiss(p): boolean
	local notificationId = p.notificationId
	if notificationId == nil then
		return false
	end
	default:dismissNotification(notificationId)
	return true
end

return {
	parse = parse,
	listen = listen,
	dismiss = dismiss,
}