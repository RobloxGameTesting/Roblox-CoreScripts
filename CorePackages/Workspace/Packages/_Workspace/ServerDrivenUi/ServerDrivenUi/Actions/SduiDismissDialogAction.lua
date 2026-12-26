local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent
local CentralOverlay = require(parent.CentralOverlay)
local CloseCentralOverlay = CentralOverlay.Thunks.CloseCentralOverlay

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType
local SduiActionType = SduiCoreSystem.SduiActionType

local function SduiDismissDialogAction(p, _, p2, _)
	local actionParams = p and p.actionParams or nil
	if actionParams == nil then
		p2.dependencies.logger.reportError(SduiErrorType.InvalidActionParams, {
			name = SduiActionType.DismissDialog,
			message = "Missing actionParams",
		}, p2.appPage)
		return
	end

	assert(actionParams, "actionParams must exist")
	if actionParams.dialogType == "centralOverlay" then
		local dispatch = p2.dependencies.dispatch
		dispatch(CloseCentralOverlay())
	end
end

return SduiDismissDialogAction