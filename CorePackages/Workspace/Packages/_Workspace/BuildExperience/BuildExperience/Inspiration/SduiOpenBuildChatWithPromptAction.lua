local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiActionType = SduiCoreSystem.SduiActionType
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local getStringParam = SduiCoreSystem.SduiActionParams.getStringParam

local BuildInspirationPageScopeFields = require(script.Parent.BuildInspirationPageScopeFields)
local getBuildInspirationPageScopeHandler = require(script.Parent.getBuildInspirationPageScopeHandler)

local function SduiOpenBuildChatWithPromptAction(player, _, p, _)
	local actionParams = player and player.actionParams
	local stringParam = if actionParams then getStringParam(actionParams, "prompt") else nil
	if stringParam == nil or string.match(stringParam, "^%s*$") then
		p.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.OpenBuildChatWithPrompt,
			message = "Missing or blank prompt",
			propName = "prompt",
		}, p.appPage)
		return
	end

	local buildInspirationPageScopeHandler = getBuildInspirationPageScopeHandler(
		p,
		BuildInspirationPageScopeFields.OpenChatWithPrompt,
		SduiActionType.OpenBuildChatWithPrompt
	)
	if buildInspirationPageScopeHandler then
		buildInspirationPageScopeHandler(stringParam)
	end
end

return SduiOpenBuildChatWithPromptAction