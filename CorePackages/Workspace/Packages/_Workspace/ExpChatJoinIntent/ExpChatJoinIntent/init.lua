local JoinIntentStore = require(script.JoinIntentStore)
local FStringOpenChatOnJoinNotificationTypes = require(script.Flags.FStringOpenChatOnJoinNotificationTypes)

local currentJoinIntentStore
local function getDefaultStore() -- 3 equivalent calls inferred from this helper
	local currentJoinIntentStore2 = currentJoinIntentStore
	if currentJoinIntentStore2 then
		return currentJoinIntentStore2
	end
	local joinIntentStore = JoinIntentStore.new({ notificationTypes = FStringOpenChatOnJoinNotificationTypes })
	currentJoinIntentStore = joinIntentStore
	return joinIntentStore
end

return {
	["jest.config"] = script["jest.config"],
	FStringOpenChatOnJoinNotificationTypes = FStringOpenChatOnJoinNotificationTypes,
	JoinIntentStore = JoinIntentStore,
	handleDeeplinkTap = function(self)
		getDefaultStore():handleDeeplinkTap(self) -- inferred equivalent call
	end,
	read = function(p: number)
		return getDefaultStore():read(p) -- inferred equivalent call
	end,
	getIntent = function()
		return getDefaultStore():getIntent() -- inferred equivalent call
	end,
}