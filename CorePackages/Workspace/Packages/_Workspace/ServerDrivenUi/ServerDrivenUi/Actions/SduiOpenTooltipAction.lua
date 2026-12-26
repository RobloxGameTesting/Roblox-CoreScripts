local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local closeCentralOverlay = require(parent.CentralOverlay).Thunks.CloseCentralOverlay
local Responsive = require(parent.Responsive)
local GetInputModeStore = Responsive.GetInputModeStore
local OpenInfoPeekView = require(parent.DiscoveryRouting).OpenInfoPeekView
local OpenCloseOnlyInteractiveAlert = require(parent.DiscoveryRouting).OpenCloseOnlyInteractiveAlert

local SduiCoreSystem = require(parent.SduiCoreSystem)
local SduiResponsiveHelpers = SduiCoreSystem.SduiResponsiveHelpers

local function SduiOpenTooltipAction(p, _, p2)
	local dispatch = p2.dependencies.dispatch

	local portraitOrientation = SduiResponsiveHelpers.isPortraitOrientation()
	local lastInputType = GetInputModeStore(false).getLastInputType(false)

	local tooltipInfoText = p and p.actionParams and p.actionParams.tooltipInfoText or ""

	local tooltipTitle = p and p.actionParams and p.actionParams.tooltipTitle or ""
	if lastInputType == Responsive.Input.Touch and portraitOrientation then
		dispatch(OpenInfoPeekView(tooltipTitle, tooltipInfoText))
	else
		dispatch(OpenCloseOnlyInteractiveAlert(tooltipTitle, tooltipInfoText, function()
			return dispatch(closeCentralOverlay())
		end))
	end
end

return SduiOpenTooltipAction