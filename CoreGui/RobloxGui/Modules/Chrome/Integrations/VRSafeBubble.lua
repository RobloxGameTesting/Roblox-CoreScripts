local Chrome = script:FindFirstAncestor("Chrome")
local CorePackages = game:GetService("CorePackages")
local RbxAnalyticsService = game:GetService("RbxAnalyticsService")

local isSpatial = require(CorePackages.Workspace.Packages.AppCommonLib).isSpatial
local VRHub = require(CorePackages.Workspace.Packages.VrCommon).VRHub
local AppCommonLib = require(CorePackages.Workspace.Packages.AppCommonLib)
local Signal = AppCommonLib.Signal
local Service = require(Chrome.Service)
local ChromeUtils = require(Chrome.ChromeShared.Service.ChromeUtils)
local CommonIcon = require(Chrome.Integrations.CommonIcon)
local MappedSignal = ChromeUtils.MappedSignal

local initialAvailability
if isSpatial() then
	initialAvailability = Service.AvailabilitySignal.Available
else
	initialAvailability = Service.AvailabilitySignal.Unavailable
end

local signal = Signal.new()
local mappedSignal = MappedSignal.new(signal, function()
	return VRHub.SafetyBubble and VRHub.SafetyBubble.enabled
end)

if VRHub.SafetyBubble then
	VRHub.SafetyBubble.Toggled.Event:Connect(function()
		signal:fire()
	end)
end

local result = Service:register({
	initialAvailability = initialAvailability,
	id = "vr_safety_bubble",
	label = "CoreScripts.VRFTUX.Heading.SafetyBubble.Title",
	isActivated = mappedSignal,
	activated = function()
		VRHub:ToggleSafetyBubble()
		RbxAnalyticsService:ReportCounter("VR-BottomBar-Safety")
	end,
	components = {
		Icon = function()
			return CommonIcon(
				"rbxasset://textures/ui/MenuBar/icon_safety_off.png",
				"rbxasset://textures/ui/MenuBar/icon_safety_on.png",
				mappedSignal
			)
		end,
	},
})

return result