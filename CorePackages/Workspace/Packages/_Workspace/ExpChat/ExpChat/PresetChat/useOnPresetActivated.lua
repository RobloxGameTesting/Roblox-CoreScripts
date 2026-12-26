local TextChatService = game:GetService("TextChatService")

local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local ExpChatShared = require(parent.ExpChatShared)
local React = require(parent.React)

local GetPresetChatStore = require(ExpChat.Stores.GetPresetChatStore)
local sendPreset = require(script.Parent.sendPreset)
local FFlagExpChatUniverseChatPresetEnabled = require(ExpChat.Flags.FFlagExpChatUniverseChatPresetEnabled)

local FFlagExpChatPresetChatAutocompleteEnabled = require(ExpChat.Flags.FFlagExpChatPresetChatAutocompleteEnabled)
local FFlagExpChatPresetTrayDismissAnalytics = require(ExpChat.Flags.FFlagExpChatPresetTrayDismissAnalytics)
local v = ExpChatShared.Flags.FIntPresetChatCooldownLuaMs / 1000

local result = ExpChatShared.Logger:new("ExpChat/PresetChat/useOnPresetActivated")

local function getRBXGeneralChannel(): Instance? -- 1 equivalent call inferred from this helper
	local rbxGeneral = TextChatService:FindFirstChild("RBXGeneral", true)
	if rbxGeneral and rbxGeneral:IsA("TextChannel") then
		return rbxGeneral
	end
	return nil
end

local function useOnPresetActivated(p)
	local presetChatStore = GetPresetChatStore(false)
	local textChannel = p.textChannel
	local closePresetTray = p.closePresetTray

	return React.useCallback(function(p: string)
		if FFlagExpChatPresetTrayDismissAnalytics and presetChatStore.getIsTrayOpen(false) then
			presetChatStore.incrementPresetClickCount(p)
		end

		if FFlagExpChatPresetChatAutocompleteEnabled then
			presetChatStore.setPresetCooldownEndsAt(os.clock() + v)

			local result2 = sendPreset(p, textChannel)
			if result2 ~= "Sent" then
				presetChatStore.setPresetCooldownEndsAt(nil)
			end

			if result2 == "NoChannel" then
				result:warning("Preset {} activated but no target text channel was provided; skipping send.", p)
				closePresetTray()
				return
			end

			if not FFlagExpChatPresetTrayDismissAnalytics then
				presetChatStore.incrementPresetClickCount(p)
			end
			closePresetTray()
			return
		end

		local currentTextChannel = textChannel

		if currentTextChannel ~= nil and currentTextChannel.Name ~= "RBXGeneral" then
			currentTextChannel = getRBXGeneralChannel() -- inferred equivalent call
		end

		presetChatStore.setPresetCooldownEndsAt(os.clock() + v)

		if currentTextChannel then
			local success = pcall(function()
				currentTextChannel:SendPresetAsync(p)
			end)
			if not success then
				presetChatStore.setPresetCooldownEndsAt(nil)
			end
		elseif not FFlagExpChatUniverseChatPresetEnabled then
			result:warning("Preset {} activated but no target text channel was provided; skipping send.", p)
			presetChatStore.setPresetCooldownEndsAt(nil)
			closePresetTray()
			return
		else
			local success = pcall(function()
				TextChatService:SendUniverseChatPresetAsync(p)
			end)
			if not success then
				presetChatStore.setPresetCooldownEndsAt(nil)
			end
		end

		if not FFlagExpChatPresetTrayDismissAnalytics then
			presetChatStore.incrementPresetClickCount(p)
		end
		closePresetTray()
	end, { textChannel, presetChatStore, closePresetTray })
end

return useOnPresetActivated