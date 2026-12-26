local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local Signals = require(parent.Signals)
local SharedFlags = require(parent.SharedFlags)
local createUserChatSettingStore = require(script.createUserChatSettingStore)

local FFlagAIRephraseSettingEnabled = SharedFlags.FFlagAIRephraseSettingEnabled
local FFlagChatSummariesSettingEnabled = SharedFlags.FFlagChatSummariesSettingEnabled

local function applyAIRephraseFeatureValue(value: string, kind: string, callback, callback2) -- 1 equivalent call inferred from this helper
	if value == "AIRephraseSettingStatus" then
		callback(kind == "Enabled" or kind == "Disabled")
		callback2(kind == "Enabled")
	end
end

local function buildAIRephraseConfig()
	return {
		setupListener = function(_, _)
			return function() end
		end,
		buildFeatureValueHandler = function(callback, callback2)
			return function(a: string, b: string)
				applyAIRephraseFeatureValue(a, b, callback, callback2) -- inferred equivalent call
			end
		end,
		onSetEnabled = function(flag: boolean, callback)
			callback(flag)
		end,
		requiresChatEnabled = true,
	}
end

local function applyChatSummariesFeatureValue(value: string, kind: string, callback, callback2) -- 1 equivalent call inferred from this helper
	if value == "AllowThirdPartySummary" then
		callback(kind == "Enabled" or kind == "Disabled")
		callback2(kind == "Enabled")
	end
end

local function buildChatSummariesConfig()
	return {
		setupListener = function(_, _)
			return function() end
		end,
		buildFeatureValueHandler = function(callback, callback2)
			return function(a: string, b: string)
				applyChatSummariesFeatureValue(a, b, callback, callback2) -- inferred equivalent call
			end
		end,
		onSetEnabled = function(flag: boolean, callback)
			callback(flag)
		end,
		requiresChatEnabled = false,
	}
end

local computed = if FFlagAIRephraseSettingEnabled
	then Signals.createComputed(function()
		return createUserChatSettingStore(buildAIRephraseConfig())
	end)
	else nil

local computed2 = if FFlagChatSummariesSettingEnabled
	then Signals.createComputed(function()
		return createUserChatSettingStore(buildChatSummariesConfig())
	end)
	else nil

return {
	getAIRephraseSettingStore = computed,
	getChatSummariesSettingStore = computed2,
	updateExpChatFeatureValue = function(a: string, b: string)
		if computed then
			computed(false).setIsSettingVisible(a, b)
		end
		if computed2 then
			computed2(false).setIsSettingVisible(a, b)
		end
	end,
}