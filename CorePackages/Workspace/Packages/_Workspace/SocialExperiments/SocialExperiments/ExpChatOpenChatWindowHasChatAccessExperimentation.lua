local SocialExperiments = script:FindFirstAncestor("SocialExperiments")
local parent = SocialExperiments.Parent

local ExperimentCacheManager = require(parent.ExperimentCacheManager).ExperimentCacheManager

local defineFastString = game:DefineFastString(
	"ExpChatOpenChatWindowHasChatAccessExperimentLayer",
	"User.Communication.OpenChatWindow.HasChatAccess.UserId"
)

local done = false

local function logExposure()
	if done then
		return
	end

	done = true

	pcall(function()
		ExperimentCacheManager.default:logLayerExposure(defineFastString)
	end)
end

return { logExposure = logExposure }