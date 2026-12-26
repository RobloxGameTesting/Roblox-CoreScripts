local CustomForms = script:FindFirstAncestor("CustomForms")
local parent = CustomForms.Parent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiActionType = SduiCoreSystem.SduiActionType
local SduiComponentType = SduiCoreSystem.SduiComponentType
local getSduiActionHandlerRegistry = SduiCoreSystem.getSduiActionHandlerRegistry
local getSduiComponentRegistry = SduiCoreSystem.getSduiComponentRegistry
local SharedFlags = require(parent.SharedFlags)

local fFlagSduiApiStoreUpdateInputData = SharedFlags.FFlagSduiCustomFormEnabled
	and SharedFlags.FFlagSduiUnwrapStructPropEnvelope
	and SharedFlags.FFlagSduiApiStoreUpdateInputData

local function registerCustomFormActions()
	local v = {
		[SduiActionType.SubmitCustomFormResponse] = if fFlagSduiApiStoreUpdateInputData
			then {
				lazyHandler = function()
					return require(CustomForms.Sdui.SduiSubmitCustomFormResponseAction)
				end,
				skipUnifiedLogging = false,
			}
			else nil,

		[SduiActionType.RefreshCustomFormResults] = if fFlagSduiApiStoreUpdateInputData
			then {
				lazyHandler = function()
					return require(CustomForms.Sdui.SduiRefreshCustomFormResultsAction)
				end,
				skipUnifiedLogging = true,
			}
			else nil,
	}

	getSduiActionHandlerRegistry().registerActionHandlerConfigs(v)
end

local function registerCustomFormComponents()
	local v = {
		[SduiComponentType.CustomForm] = if fFlagSduiApiStoreUpdateInputData
			then {
				getLazyComponent = function()
					return require(CustomForms.Sdui.SduiCustomForm)
				end,
			}
			else nil,
	}

	getSduiComponentRegistry().registerComponentDefinitions(v)
end

local function registerCustomForms()
	registerCustomFormActions()
	registerCustomFormComponents()
end

return {
	registerCustomForms = registerCustomForms,
	registerCustomFormActions = registerCustomFormActions,
	registerCustomFormComponents = registerCustomFormComponents,
}