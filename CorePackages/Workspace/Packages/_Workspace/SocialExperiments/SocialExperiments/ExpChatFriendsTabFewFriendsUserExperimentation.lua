local IXPService = game:GetService("IXPService")

local defineFastString = game:DefineFastString(
	"ExpChatFriendsTabFewFriendsUserExperimentLayer",
	"ExperienceChat.FriendsTab.FewFriendsUser"
)

local done = false

local function logExposure()
	if done then
		return
	end

	done = true

	pcall(function()
		IXPService:LogFlagLinkedUserLayerExposure(defineFastString)
	end)
end

return { logExposure = logExposure }