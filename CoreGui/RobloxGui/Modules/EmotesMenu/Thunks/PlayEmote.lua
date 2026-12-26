local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local Players = game:GetService("Players")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")

local LocalPlayer = Players.LocalPlayer

local parent = script.Parent
local parent2 = parent.Parent

local actions = parent2.Actions

local Analytics = require(parent2.Analytics)
local Constants = require(parent2.Constants)

local eventStream = require(CorePackages.Workspace.Packages.Analytics).AnalyticsReporters.EventStream

local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)

local MaybeSendEmoteFailureAnalyticsFromPlayer = require(CoreGui.RobloxGui.Modules.EmotesMenu.Utility.MaybeSendEmoteFailureAnalyticsFromPlayer)

local HideMenu = require(actions.HideMenu)
local HideError = require(actions.HideError)
local ShowError = require(actions.ShowError)

local result = Analytics.new():withEventStream(eventStream.new(RbxAnalyticsService))

local function handlePlayFailure(object, key, p, p2)
	if key then
		result:onEmoteFailed(p, p2, key)

		local locale = object:getState().locale
		local errorMessage = Constants.LocalizationKeys.ErrorMessages[key]
		local formatted = RobloxTranslator:FormatByKeyForLocale(errorMessage, locale)

		object:dispatch(ShowError(formatted))
		delay(Constants.ErrorDisplayTimeSeconds, function()
			object:dispatch(HideError())
		end)
	end

	object:dispatch(HideMenu())
end

local function PlayEmote(_, p, p2, _, _)
	return function(object)
		local maybeSendEmoteFailureAnalyticsFromPlayer = MaybeSendEmoteFailureAnalyticsFromPlayer(
			LocalPlayer,
			function(p3)
				handlePlayFailure(object, p3, p, p2)
			end
		)
		if maybeSendEmoteFailureAnalyticsFromPlayer then
			return
		end

		object:dispatch(HideMenu())

		local humanoid = LocalPlayer.Character:FindFirstChildOfClass("Humanoid")
		local function callback()
			return humanoid:PlayEmoteAndGetAnimTrackById(p2)
		end

		local success, result2 = pcall(callback)

		if success and result2 then
			result:onEmotePlayed(p, p2)
		else
			handlePlayFailure(object, Constants.ErrorTypes.TemporarilyUnavailable, p, p2)
		end
	end
end

return PlayEmote