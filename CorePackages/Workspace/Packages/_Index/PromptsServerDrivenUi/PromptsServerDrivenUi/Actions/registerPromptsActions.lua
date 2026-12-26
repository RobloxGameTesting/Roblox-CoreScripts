local PromptsServerDrivenUi = script:FindFirstAncestor("PromptsServerDrivenUi")
local parent = PromptsServerDrivenUi.Parent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiActionType = SduiCoreSystem.SduiActionType
local getSduiActionHandlerRegistry = SduiCoreSystem.getSduiActionHandlerRegistry

local FFlagSduiDismissPromptAction = require(parent.SharedFlags).FFlagSduiDismissPromptAction
local FFlagLuaAppSduiMovePromptsActions = require(parent.SharedFlags).FFlagLuaAppSduiMovePromptsActions

local FFlagSduiRequestPushNotificationPermissionActionHandler = require(parent.SharedFlags).FFlagSduiRequestPushNotificationPermissionActionHandler
local FFlagSduiMilestoneCountActions = require(parent.SharedFlags).FFlagSduiMilestoneCountActions

local function registerPromptsActions()
	local v = {
		[SduiActionType.DismissPrompt] = if FFlagLuaAppSduiMovePromptsActions and FFlagSduiDismissPromptAction
			then {
				lazyHandler = function()
					return require(PromptsServerDrivenUi.Actions.SduiDismissPromptAction)
				end,
				skipUnifiedLogging = false,
			}
			else nil,

		[SduiActionType.RequestPushNotificationPermission] = if FFlagSduiRequestPushNotificationPermissionActionHandler
			then {
				lazyHandler = function()
					return require(PromptsServerDrivenUi.Actions.SduiRequestPushNotificationPermissionAction)
				end,
				skipUnifiedLogging = false,
			}
			else nil,

		[SduiActionType.IncrementMilestoneCount] = if FFlagSduiMilestoneCountActions
			then {
				lazyHandler = function()
					return require(PromptsServerDrivenUi.Actions.SduiIncrementMilestoneCountAction)
				end,
				skipUnifiedLogging = false,
			}
			else nil,

		[SduiActionType.SetMilestoneCount] = if FFlagSduiMilestoneCountActions
			then {
				lazyHandler = function()
					return require(PromptsServerDrivenUi.Actions.SduiSetMilestoneCountAction)
				end,
				skipUnifiedLogging = false,
			}
			else nil,
	}

	getSduiActionHandlerRegistry().registerActionHandlerConfigs(v)
end

return registerPromptsActions