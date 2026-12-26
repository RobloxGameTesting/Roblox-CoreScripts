local ServerTriggeredModals = script:FindFirstAncestor("ServerTriggeredModals")
local parent = ServerTriggeredModals.Parent

local AppPage = require(parent.RobloxAppEnums).AppPage
local PromptsEntryPoint = require(script.Parent.Parent.PromptsEntryPoint)

local SharedFlags = require(parent.SharedFlags)
local defineFastFlag = game:DefineFastFlag("LuaAppPromptsHomepageConfigName", false)
local FFlagEdpGameLeavePromptsHandlerEnabled = SharedFlags.FFlagEdpGameLeavePromptsHandlerEnabled
local FFlagEdpOpenPromptsHandlerEnabled = SharedFlags.FFlagEdpOpenPromptsHandlerEnabled
local FFlagLuaAppEnableSduiHomePage = SharedFlags.FFlagLuaAppEnableSduiHomePage
local FFlagChatPushUpsellPromptsEnabled = SharedFlags.FFlagChatPushUpsellPromptsEnabled
local FFlagNotificationStreamPromptsHandlerEnabled = SharedFlags.FFlagNotificationStreamPromptsHandlerEnabled
local FFlagEventRsvpPushUpsellEnabled = SharedFlags.FFlagEventRsvpPushUpsellEnabled

local dict = {
	[PromptsEntryPoint.HomepageLaunch] = if defineFastFlag or FFlagLuaAppEnableSduiHomePage
		then {
			appPage = AppPage.Home,
			surfaceKey = "Prompts",
			configKey = "Prompts" .. PromptsEntryPoint.HomepageLaunch,
		}
		else {
			appPage = AppPage.Home,
			surfaceKey = AppPage.Home,
			configKey = AppPage.Home,
		},

	[PromptsEntryPoint.SelfUserProfileOpen] = {
		appPage = AppPage.ProfilePlatform,
		surfaceKey = AppPage.ProfilePlatform,
		configKey = "ProfileCompletion",
	},
	[PromptsEntryPoint.ChartsLaunch] = {
		appPage = AppPage.Games,
		surfaceKey = "ChartsPrompts",
		configKey = "Prompts" .. PromptsEntryPoint.ChartsLaunch,
	},
	[PromptsEntryPoint.ExperienceDetailsPageSessionEnd] = if FFlagEdpGameLeavePromptsHandlerEnabled
		then {
			appPage = AppPage.ExperienceDetail,
			surfaceKey = "ExperienceDetailsPrompts",
			configKey = "Prompts" .. PromptsEntryPoint.ExperienceDetailsPageSessionEnd,
		}
		else nil,

	[PromptsEntryPoint.ExperienceDetailsPageOpen] = if FFlagEdpOpenPromptsHandlerEnabled
		then {
			appPage = AppPage.ExperienceDetail,
			surfaceKey = "ExperienceDetailsOpenPrompts",
			configKey = "Prompts" .. PromptsEntryPoint.ExperienceDetailsPageOpen,
		}
		else nil,

	[PromptsEntryPoint.ChatLandingOpen] = if FFlagChatPushUpsellPromptsEnabled
		then {
			appPage = AppPage.Chat,
			surfaceKey = "ChatLandingPrompts",
			configKey = "Prompts" .. PromptsEntryPoint.ChatLandingOpen,
		}
		else nil,

	[PromptsEntryPoint.NotificationStreamOpen] = if FFlagNotificationStreamPromptsHandlerEnabled
		then {
			appPage = AppPage.Notifications,
			surfaceKey = "NotificationStreamPrompts",
			configKey = "Prompts" .. PromptsEntryPoint.NotificationStreamOpen,
		}
		else nil,

	[PromptsEntryPoint.AppEventRsvpGoing] = if FFlagEventRsvpPushUpsellEnabled
		then {
			appPage = AppPage.ExperienceDetail,
			surfaceKey = "EventRsvpGoingPrompts",
			configKey = "Prompts" .. PromptsEntryPoint.AppEventRsvpGoing,
		}
		else nil,
}

local function getEntryPointSurfaceConfig(key, p: string?)
	local entry = dict[key]
	assert(entry ~= nil, `PromptsHandler: missing surface config for entry point "{key}"`)
	if (FFlagEdpGameLeavePromptsHandlerEnabled or FFlagEdpOpenPromptsHandlerEnabled) and p ~= nil then
		return {
			appPage = entry.appPage,
			surfaceKey = entry.surfaceKey,
			configKey = `{entry.configKey}-{p}`,
		}
	end
	return entry
end

return getEntryPointSurfaceConfig