local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local SocialExperiments = require(parent.SocialExperiments)

local enableInExpChatRewrite = game:GetEngineFeature("EnableInExpChatRewrite")
local deviceNameBlackListString = game:DefineFastString("InExpChatRewriteDeviceNameBlackList", "")
local osVersionBlackListString = game:DefineFastString("InExpChatRewriteOsVersionBlackList", "")
local enabled = game:DefineFastFlag("EnableDeviceGateForInExpChatRewrite", false)

if enableInExpChatRewrite and enabled then
	return not SocialExperiments.GetIsDeviceGated({
		enabled = enabled,
		featureName = SocialExperiments.DeviceGateFeature.InExpChatRewrite,
		deviceNameBlackListString = deviceNameBlackListString,
		osVersionBlackListString = osVersionBlackListString,
	})
end
return enableInExpChatRewrite