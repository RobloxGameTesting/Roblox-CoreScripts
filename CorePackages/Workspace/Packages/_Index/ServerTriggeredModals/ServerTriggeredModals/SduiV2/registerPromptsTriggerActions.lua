local ServerTriggeredModals = script:FindFirstAncestor("ServerTriggeredModals")
local parent = ServerTriggeredModals.Parent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiActionType = SduiCoreSystem.SduiActionType
local getSduiActionHandlerRegistry = SduiCoreSystem.getSduiActionHandlerRegistry

local function registerPromptsTriggerActions()
	local v = {
		[SduiActionType.FetchPrompts] = {
			lazyHandler = function()
				return require(script.Parent.SduiFetchPromptsAction).handler
			end,
			skipUnifiedLogging = true,
		},
	}

	getSduiActionHandlerRegistry().registerActionHandlerConfigs(v)
end

return registerPromptsTriggerActions