local Players = game:GetService("Players")

local ServerDrivenUi = script:FindFirstAncestor("ServerDrivenUi")
local parent = ServerDrivenUi.Parent

local DiscoveryAnalytics = require(parent.DiscoveryAnalytics)
local gameCreatePrivateGame = DiscoveryAnalytics.Events.gameCreatePrivateGame

local SduiCoreSystem = require(parent.SduiCoreSystem)
local getActionTelemetryFieldValue = SduiCoreSystem.getActionTelemetryFieldValue
local SduiErrorType = SduiCoreSystem.SduiErrors.SduiErrorType

local function SduiExperienceDetailsCreatePrivateServerTelemetryHandler(player, p, p2)
	local actionTelemetryFieldValue = getActionTelemetryFieldValue(player, p, "placeId")
	if actionTelemetryFieldValue == nil then
		p2.dependencies.logger.reportError(
			SduiErrorType.InvalidActionParams,
			{ message = "ExperienceDetailsCreatePrivateServer telemetry missing placeId" },
			p2.appPage
		)
		return
	end
	local actionTelemetryFieldValue2 = getActionTelemetryFieldValue(player, p, "ctx") or "ExperienceDetailsOverflow"
	local localPlayer = Players.LocalPlayer
	if localPlayer == nil then
		return
	end
	gameCreatePrivateGame({
		ctx = actionTelemetryFieldValue2,
		uid = tostring(localPlayer.UserId),
		placeId = tostring(actionTelemetryFieldValue),
	}, actionTelemetryFieldValue2)
end

return SduiExperienceDetailsCreatePrivateServerTelemetryHandler