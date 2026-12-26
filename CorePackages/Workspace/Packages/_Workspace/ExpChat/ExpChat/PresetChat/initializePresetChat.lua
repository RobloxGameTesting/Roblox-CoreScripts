local TextChatService = game:GetService("TextChatService")
local gameSettings = UserSettings().GameSettings

local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local ExpChatShared = require(parent.ExpChatShared)

local EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint = require(parent.SharedFlags).EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint

local createPresetChatStore = require(ExpChat.Stores.GetPresetChatStore.createPresetChatStore)

local result = ExpChatShared.Logger:new("ExpChat/PresetChat/initializePresetChat")

local function getPresetsFromEngine()
	return TextChatService:GetPresetsAsync()
end

local function fetchPresets(data, flag: boolean?, callback) -- 3 equivalent calls inferred from this helper
	task.spawn(function()
		local success, result2 = pcall(callback)

		if flag then
			if not success then
				result:warning("GetPresetsAsync failed: {}", tostring(result2))
			end
			return
		end

		if not success then
			result:warning("GetPresetsAsync failed: {}", tostring(result2))
			data.setIsLoading(false)
			return
		end

		if not result2 then
			data.setIsLoading(false)
			return
		end

		local v
		if EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint then
			v = result2.status
		else
			v = result2.accessLevel
		end
		local accessLevel = v or "Disabled"
		data.setAccessLevel(accessLevel)

		if accessLevel ~= "Disabled" then
			local version = result2.version
			if not EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint and (not version or version == "") then
				result:warning("Missing version in GetPresetsAsync response, treating as disabled")
				data.setAccessLevel("Disabled")
				data.setIsLoading(false)
				return
			end

			local categoryGroups = result2.categoryGroups
			if categoryGroups and #categoryGroups > 0 then
				data.setCategoryGroups(categoryGroups)
				data.setVersion(version or "")
				data.setIsEnabled(true)
			end
		end

		data.setIsLoading(false)
	end)
end

local function initializePresetChat(data, flag: boolean?, callback)
	local callback2 = callback or getPresetsFromEngine
	fetchPresets(data, flag, callback2) -- inferred equivalent call

	gameSettings:GetPropertyChangedSignal("ChatTranslationLocale"):Connect(function()
		if not flag then
			data.setIsLoading(true)
		end
		fetchPresets(data, flag, callback2) -- inferred equivalent call
	end)

	gameSettings:GetPropertyChangedSignal("ChatTranslationEnabled"):Connect(function()
		if not flag then
			data.setIsLoading(true)
		end
		fetchPresets(data, flag, callback2) -- inferred equivalent call
	end)
end

return initializePresetChat