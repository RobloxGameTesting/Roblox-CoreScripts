local CorePackages = game:GetService("CorePackages")
local Players = game:GetService("Players")

local createVoiceRestrictionController = require(CorePackages.Workspace.Packages.VoiceChat.createVoiceRestrictionController)
local UniversalFeatureRestrictions = require(CorePackages.Workspace.Packages.UniversalFeatureRestrictions)

local function showUFRVoiceRestriction(data)
	local localPlayer = Players.LocalPlayer
	if not localPlayer then
		return
	end
	local userId = localPlayer.UserId

	local manager = data.manager
	local analytics = manager.Analytics
	local banReason = data.settings.banReason
	local previousSessionId = if manager.service then manager.previousSessionId else ""

	local flag = false
	local flag2 = false
	local done = false

	local function logBanDialogEvent(p: string) -- 3 equivalent calls inferred from this helper
		analytics:reportBanMessageEvent(p)
		analytics:reportBanMessageEventV2(p, banReason, userId, previousSessionId)
	end

	UniversalFeatureRestrictions.showFeatureRestriction(UniversalFeatureRestrictions.AbuseVector.Voice, {
		onShown = function()
			if not flag then
				flag = true
				logBanDialogEvent("Shown") -- inferred equivalent call
			end
		end,
		onAppeal = function()
			flag2 = true
			logBanDialogEvent("Denied") -- inferred equivalent call
		end,
		onDismiss = function()
			if done then
				return
			end
			done = true
			if not flag2 then
				logBanDialogEvent("Acknowledged") -- inferred equivalent call
			end
		end,
		onAcknowledgementSuccess = data.onAcknowledgementSuccess,
	})
end

return showUFRVoiceRestriction