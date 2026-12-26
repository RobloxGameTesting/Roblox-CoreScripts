local SduiSharedContent = script:FindFirstAncestor("SduiSharedContent")
local parent = SduiSharedContent.Parent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local ToastRodux = require(parent.ToastRodux)

local SetCurrentToastMessage = ToastRodux.Actions.SetCurrentToastMessage
local ToastType = ToastRodux.Enums.ToastType

local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local SduiActionType = SduiCoreSystem.SduiActionType
local getSduiActionHandlerRegistry = SduiCoreSystem.getSduiActionHandlerRegistry

local SduiActionParams = SduiCoreSystem.SduiActionParams
local getStringParam = SduiActionParams.getStringParam
local getBooleanParam = SduiActionParams.getBooleanParam

local SduiDismissPromptAction = require(SduiSharedContent.Actions.SduiDismissPromptAction)

local FFlagSduiDismissPromptAction = require(parent.SharedFlags).FFlagSduiDismissPromptAction
local FFlagLuaAppSduiMovePromptsActions = require(parent.SharedFlags).FFlagLuaAppSduiMovePromptsActions

local function SduiShowToastAction(p, level, p2, _)
	local actionParams = p and p.actionParams or nil
	if actionParams == nil then
		p2.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.ShowToast,
			message = "Missing actionParams",
		}, p2.appPage)
		return
	end

	local stringParam = getStringParam(actionParams, "toastMessage")
	if stringParam == nil then
		p2.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.ShowToast,
			message = "Missing actionParam: toastMessage",
			propName = "toastMessage",
		}, p2.appPage)
		return
	end

	local stringParam2 = getStringParam(actionParams, "toastType")
	local toastType
	if stringParam2 and ToastType[stringParam2] then
		toastType = ToastType[stringParam2]
	else
		toastType = ToastType.SuccessConfirmation
	end

	p2.dependencies.dispatch(SetCurrentToastMessage({
		toastMessage = stringParam,
		isLocalized = true,
		toastType = toastType,
	}))

	if FFlagSduiDismissPromptAction and getBooleanParam(actionParams, "dismissPrompt", false) then
		local v = {
			actionType = SduiActionType.DismissPrompt,
			actionParams = {
				promptType = actionParams.promptType,
				promptId = actionParams.promptId,
			},
		}
		if FFlagLuaAppSduiMovePromptsActions then
			local actionHandlerConfig = getSduiActionHandlerRegistry().getActionHandlerConfig(SduiActionType.DismissPrompt)
			if actionHandlerConfig and actionHandlerConfig.handler then
				actionHandlerConfig.handler(v, level, p2)
			else
				p2.dependencies.logger.reportError(SduiErrorType.FailedToExecuteAction, {
					name = SduiActionType.ShowToast,
					message = "DismissPrompt handler is not registered",
					propName = "dismissPrompt",
				}, p2.appPage)
			end
		else
			SduiDismissPromptAction(v, level, p2)
		end
	end
end

return SduiShowToastAction