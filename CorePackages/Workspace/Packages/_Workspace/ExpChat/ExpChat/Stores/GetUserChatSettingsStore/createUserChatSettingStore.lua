local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local Signals = require(parent.Signals)
local createSignal = Signals.createSignal
local createComputed = Signals.createComputed

local GetChatStatusStore = require(script.Parent.Parent.GetChatStatusStore)

return function(data)
	local signal, v = createSignal(false)
	local signal2, v2 = createSignal(false)
	local requiresChatEnabled = data.requiresChatEnabled ~= nil and data.requiresChatEnabled
	local chatStatusStore = GetChatStatusStore(false)

	local computed = createComputed(function(p)
		if requiresChatEnabled then
			return signal(p) and chatStatusStore.getChatStatus(p) == "Enabled"
		end
		return signal(p)
	end)

	local computed2 = createComputed(function(p)
		if requiresChatEnabled then
			return signal2(p) and chatStatusStore.getChatStatus(p) == "Enabled"
		end
		return signal2(p)
	end)

	local setIsSettingVisible = if data.buildFeatureValueHandler
		then data.buildFeatureValueHandler(v, v2)
		else function(_: string, _: string) end

	local cleanup = data.setupListener(v, v2)

	return {
		getIsSettingVisible = computed,
		getIsSettingEnabled = computed2,
		setIsSettingVisible = setIsSettingVisible,
		setIsSettingEnabled = function(isSettingEnabled: boolean)
			data.onSetEnabled(isSettingEnabled, v2)
		end,
		initialize = data.onInitialize or function() end,
		cleanup = cleanup,
	}
end