local GenericChallenges = script:FindFirstAncestor("GenericChallenges")
local ChallengeType = require(GenericChallenges.Types.ChallengeType)
local TwoStepVerificationActionType = require(GenericChallenges.Types.TwoStepVerificationActionType)
local RenderChallenge = require(script.Parent.RenderChallenge)

return function(data)
	local callbacks = data.callbacks
	local onLoadFailed = callbacks.onLoadFailed or callbacks.onInvalidated
	local renderChallenge = data.renderChallenge or RenderChallenge

	local done = false
	local function settleOnce(): boolean -- 4 equivalent calls inferred from this helper
		if done then
			return false
		end
		done = true
		return true
	end

	renderChallenge({
		title = data.title or "Authentication.Login.Label.TwoStepVerification",
		challengeType = ChallengeType.TwoStepVerification,
		challengeParameters = {
			actionType = data.actionType,
			challengeId = data.challengeId,
			userId = tostring(data.userId),
			allowRememberDevice = data.allowRememberDevice == true,
			clientSupports2svRecovery = data.clientSupports2svRecovery == true,
		},
		callbacks = {
			OnChallengeCompleted = function(p)
				if not settleOnce() then -- inferred equivalent call
					return
				end
				local data = if typeof(p) == "table" then p.data else nil
				local verificationToken = if typeof(data) == "table" then data.verificationToken else nil
				if typeof(verificationToken) ~= "string" or verificationToken == "" then
					callbacks.onInvalidated()
					return
				end
				callbacks.onVerified(verificationToken, data.rememberDevice == true)
			end,
			OnChallengeAbandoned = function()
				if settleOnce() then -- inferred equivalent call
					callbacks.onAbandoned()
				end
			end,
			OnChallengeInvalidated = function(_)
				if settleOnce() then -- inferred equivalent call
					callbacks.onInvalidated()
				end
			end,
			OnChallengeLoadFailed = function(_)
				if settleOnce() then -- inferred equivalent call
					onLoadFailed()
				end
			end,
		},
	})
end