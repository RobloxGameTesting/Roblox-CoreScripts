local Chat = game:GetService("Chat")
local RobloxReplicatedStorage = game:GetService("RobloxReplicatedStorage")

local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local Signals = require(parent.Signals)
local createSignal = Signals.createSignal
local createComputed = Signals.createComputed

local GetChatStatusStore = require(script.Parent.Parent.GetChatStatusStore)

local enableChatModerationModeLoggingRefactor = game:GetEngineFeature("EnableChatModerationModeLoggingRefactor")

return function()
	local signal, fn = createSignal(false)
	local signal2, fn2 = createSignal(false)
	local chatStatusStore = GetChatStatusStore(false)

	local moderateChatSettingUpdated

	local function setIsSettingEnabled(isSettingEnabled: boolean) -- 1 equivalent call inferred from this helper
		if enableChatModerationModeLoggingRefactor then
			Chat:RequestModerationModeEnabled(isSettingEnabled)
		elseif moderateChatSettingUpdated then
			moderateChatSettingUpdated:FireServer(isSettingEnabled)
		end
	end

	local function initialize()
		setIsSettingEnabled(false) -- inferred equivalent call
	end

	local moderationModeChangedConnection
	if enableChatModerationModeLoggingRefactor then
		local function fn3() -- 1 equivalent call inferred from this helper
			fn(Chat.ModerationMode ~= "Unsupported")
			fn2(Chat.ModerationMode == "Enabled")
		end
		moderationModeChangedConnection = Chat:GetPropertyChangedSignal("ModerationMode"):Connect(fn3)
		fn3() -- inferred equivalent call
	else
		coroutine.wrap(function()
			moderateChatSettingUpdated = RobloxReplicatedStorage:WaitForChild("ModerateChatSettingUpdated", 10)
			if moderateChatSettingUpdated then
				moderateChatSettingUpdated.OnClientEvent:Connect(function(flag: boolean)
					fn(true)
					fn2(flag)
				end)
			end
		end)()
	end

	local computed = createComputed(function(p)
		return signal(p) and chatStatusStore.getChatStatus(p) == "Enabled"
	end)
	local computed2 = createComputed(function(p)
		return signal2(p) and chatStatusStore.getChatStatus(p) == "Enabled"
	end)

	return {
		getIsSettingVisible = computed,
		getIsSettingEnabled = computed2,
		setIsSettingEnabled = setIsSettingEnabled,
		initialize = initialize,
		cleanup = function()
			if moderationModeChangedConnection then
				moderationModeChangedConnection:Disconnect()
				moderationModeChangedConnection = nil
			end
		end,
	}
end