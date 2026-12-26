local SocialServerDrivenUi = script:FindFirstAncestor("SocialServerDrivenUi")
local parent = SocialServerDrivenUi.Parent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local getBooleanParam = SduiCoreSystem.SduiActionParams.getBooleanParam
local ServerTriggeredModals = require(parent.ServerTriggeredModals)
local reportPromptImpression = ServerTriggeredModals.reportPromptImpression
local fetchPrompts = ServerTriggeredModals.fetchPrompts

local ProfilePlatformCommon = require(parent.ProfilePlatformCommon)
local createProfileCompletionPromptsConfig = ProfilePlatformCommon.Utils.createProfileCompletionPromptsConfig

local FFlagSduiOpenProfileFramesEditorSkipImpression = require(SocialServerDrivenUi.Flags.FFlagSduiOpenProfileFramesEditorSkipImpression)

local defineFastString = game:DefineFastString("ProfileFramesEditorScreen", "EditProfileImageProfilePlatform")
local defineFastString2 = game:DefineFastString("ProfileFramesUpsellPromptType", "ProfileFramesUpsell")

local function SduiOpenProfileFramesEditorAction(p, _, p2, _)
	local actionParams = p and p.actionParams or nil
	local promptId = if actionParams then actionParams.promptId else nil

	local booleanParam = FFlagSduiOpenProfileFramesEditorSkipImpression
		and actionParams ~= nil
		and getBooleanParam(actionParams, "skipPromptImpression", false)

	if reportPromptImpression and not booleanParam then
		reportPromptImpression(defineFastString2, promptId)
			:andThen(function()
				fetchPrompts(createProfileCompletionPromptsConfig(), true)
			end)
			:catch(function() end)
	end

	local navigation = p2.dependencies.getNavigation()
	navigation.navigate(defineFastString, { mode = "framesOnly" })
end

return SduiOpenProfileFramesEditorAction