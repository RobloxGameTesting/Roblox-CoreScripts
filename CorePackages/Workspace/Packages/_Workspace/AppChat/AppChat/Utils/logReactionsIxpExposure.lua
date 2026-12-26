local AppChat = script:FindFirstAncestor("AppChat")
local parent = AppChat.Parent

local UniversalAppPolicy = require(parent.UniversalAppPolicy)

local FStringAppChatReactionsIxpLayer = require(AppChat.Flags.FStringAppChatReactionsIxpLayer)

local function logReactionsIxpExposure(p, callback)
	local result = (callback or UniversalAppPolicy.getAppFeaturePolicies)()
	if not result.getPartyChatReactionsEligible() then
		return
	end

	local v = p
	if v == nil then
		if not game:GetEngineFeature("EnableLogFlagLinkedUserLayerExposure") then
			return
		end
		v = game:GetService("IXPService")
	end

	pcall(function()
		v:LogFlagLinkedUserLayerExposure(FStringAppChatReactionsIxpLayer)
	end)
end

return logReactionsIxpExposure