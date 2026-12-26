local HttpService = game:GetService("HttpService")
local MemStorageService = game:GetService("MemStorageService")

local parent = script.Parent
local getGameLaunchPlaceId = require(parent.getGameLaunchPlaceId)
local parseNotificationTypes = require(parent.parseNotificationTypes)

local JoinIntentStore = {}
JoinIntentStore.__index = JoinIntentStore

local function toJoinIntent(data)
	if type(data) ~= "table" then
		return nil
	end

	if
		data.version ~= 1
		or type(data.source) ~= "string"
		or type(data.notificationType) ~= "string"
		or type(data.placeId) ~= "number"
		or type(data.createdAt) ~= "number"
	then
		return nil
	end
	local notificationId = data.notificationId
	local chatTarget = data.chatTarget
	return {
		version = 1,
		source = data.source,
		notificationType = data.notificationType,
		notificationId = if type(notificationId) == "string" then notificationId else nil,
		chatTarget = if type(chatTarget) == "string" then chatTarget else nil,
		placeId = data.placeId,
		createdAt = data.createdAt,
	}
end

function JoinIntentStore.new(p)
	local self = {
		notificationTypes = parseNotificationTypes(p.notificationTypes),
		now = p.now or os.time,
		cachedRead = nil,
	}
	return setmetatable(self, JoinIntentStore)
end

function JoinIntentStore:handleDeeplinkTap(data)
	local notificationType = data.notificationType
	if notificationType == nil then
		return
	end
	local notificationType2 = self.notificationTypes[notificationType]
	if notificationType2 == nil then
		return
	end
	local gameLaunchPlaceId = getGameLaunchPlaceId(data.url)
	if gameLaunchPlaceId == nil then
		return
	end
	local value = {
		version = 1,
		source = data.source,
		notificationType = notificationType,
		notificationId = data.notificationId,
		chatTarget = notificationType2.chatTarget,
		placeId = gameLaunchPlaceId,
		createdAt = self.now(),
	}
	MemStorageService:SetItem("ExpChatJoinIntent", HttpService:JSONEncode(value))
end

function JoinIntentStore:read(placeId: number)
	local cachedRead = self.cachedRead
	if cachedRead then
		return cachedRead
	end

	local cachedRead2
	local expChatJoinIntent = MemStorageService:GetItem("ExpChatJoinIntent")
	if expChatJoinIntent == "" then
		cachedRead2 = { result = "none" }
	else
		MemStorageService:SetItem("ExpChatJoinIntent", "")
		local success, result = pcall(HttpService.JSONDecode, HttpService, expChatJoinIntent)
		local intent = if success then toJoinIntent(result) else nil
		if intent == nil then
			cachedRead2 = { result = "invalid" }
		elseif self.now() - intent.createdAt > 300 then
			cachedRead2 = { result = "expired", intent = intent }
		elseif intent.placeId ~= placeId then
			cachedRead2 = { result = "placeMismatch", intent = intent }
		else
			cachedRead2 = { result = "accepted", intent = intent }
		end
	end

	self.cachedRead = cachedRead2
	return cachedRead2
end

function JoinIntentStore:getIntent()
	local cachedRead = self.cachedRead
	return if cachedRead and cachedRead.result == "accepted" then cachedRead.intent else nil
end

return JoinIntentStore