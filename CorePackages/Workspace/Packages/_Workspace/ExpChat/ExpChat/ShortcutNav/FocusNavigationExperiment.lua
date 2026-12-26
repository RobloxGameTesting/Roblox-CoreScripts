local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local IXPServiceWrapper = require(parent.IxpServiceWrapper).IXPServiceWrapper

local isTabNavEnabled = game:DefineFastFlag("ExpChatFocusNavigation", false)
local isExposureLoggingEnabled = game:DefineFastFlag("ExpChatFocusNavigationIxpEnabled", false)
local isBackupExposureLoggingEnabled = game:DefineFastFlag("ExpChatFocusNavigationBackupIxpEnabled", false)

local defineFastString = game:DefineFastString("ExpChatFocusNavigationIxpLayer", "ExperienceChat.FocusNavigation")

return {
	isTabNavEnabled = isTabNavEnabled,
	isExposureLoggingEnabled = isExposureLoggingEnabled,
	isBackupExposureLoggingEnabled = isBackupExposureLoggingEnabled,
	logExposure = function()
		IXPServiceWrapper:LogFlagLinkedUserLayerExposure(defineFastString)
	end,
}