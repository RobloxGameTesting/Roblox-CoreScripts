local ProfilePlatformCommon = script:FindFirstAncestor("ProfilePlatformCommon")
local parent = ProfilePlatformCommon.Parent

local ServerTriggeredModals = require(parent.ServerTriggeredModals)
local PromptsEntryPoint = ServerTriggeredModals.PromptsEntryPoint

local SduiSharedUtilities = require(parent.SduiSharedUtilities)
local SduiLoadTimer = SduiSharedUtilities.SduiLoadTimer
local AppPage = require(parent.RobloxAppEnums).AppPage

local FFlagSduiAllowNoConfigsBuilt = require(parent.SharedFlags).FFlagSduiAllowNoConfigsBuilt
local defineFastFlag = game:DefineFastFlag("ProfileCompletionReplaceOnFetch", false)

return function()
	local loadTimer = SduiLoadTimer.createLoadTimer("ProfileCompletion")

	return {
		entryPoint = PromptsEntryPoint.SelfUserProfileOpen,
		surfaceKey = AppPage.ProfilePlatform,
		configKey = "ProfileCompletion",
		clearOnEmptyResponse = true,
		replaceOnFetch = if defineFastFlag then true else nil,
		allowNoConfigsBuilt = if FFlagSduiAllowNoConfigsBuilt then true else nil,
		loadTimer = loadTimer,
	}
end