local SocialExperiments = script:FindFirstAncestor("SocialExperiments")
local parent = SocialExperiments.Parent

local ExperimentCacheManager = require(parent.ExperimentCacheManager).ExperimentCacheManager
local SharedFlags = require(parent.SharedFlags)
local FFlagEnableGetIsVipServerOwnerRemote = SharedFlags.FFlagEnableGetIsVipServerOwnerRemote

local defineFastString = game:DefineFastString(
	"InGamePrivateServersInvitesExperimentLayer",
	"User.Communication.InGameFriendsInvite"
)

local defineFastFlag = game:DefineFastFlag("InGamePrivateServersInvitesExperimentEnabled2", false)
local defineFastFlag2 = game:DefineFastFlag("EnableInGamePrivateServersInvites2", false)
local vipServerNumericIdApi = game:GetEngineFeature("VipServerNumericIdApi")
local isOwnershipCheckEnabled = FFlagEnableGetIsVipServerOwnerRemote and vipServerNumericIdApi and defineFastFlag

local function isInTreatment()
	return isOwnershipCheckEnabled and defineFastFlag2
end

local function logExposure()
	if isOwnershipCheckEnabled then
		ExperimentCacheManager.default:logLayerExposure(defineFastString)
	end
end

return {
	isOwnershipCheckEnabled = isOwnershipCheckEnabled,
	isInTreatment = isInTreatment,
	logExposure = logExposure,
}