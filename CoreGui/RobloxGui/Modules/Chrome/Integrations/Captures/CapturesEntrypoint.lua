local Chrome = script:FindFirstAncestor("Chrome")

local CoreGui = game:GetService("CoreGui")
local CorePackages = game:GetService("CorePackages")
local StarterGui = game:GetService("StarterGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local CapturesApp = require(RobloxGui.Modules.Captures.CapturesApp)
local CapturesPolicy = require(CorePackages.Workspace.Packages.CapturesInExperience).CapturesPolicy
local Service = require(Chrome.Service)
local ChromeUtils = require(Chrome.ChromeShared.Service.ChromeUtils)
local CommonIcon = require(Chrome.Integrations.CommonIcon)
local MappedSignal = ChromeUtils.MappedSignal
local FFlagEnableConsoleExpControls = SharedFlags.FFlagEnableConsoleExpControls
local FFlagUseUIOverlayForCloudPlay = SharedFlags.FFlagUseUIOverlayForCloudPlay
local FFlagAllowGrayUnsupportedFeatures = SharedFlags.FFlagAllowGrayUnsupportedFeatures
local InExperienceCloudPlay = require(CorePackages.Workspace.Packages.InExperienceCloudPlay)
local FFlagKeepSideSheetOpenBesideMenu = SharedFlags.FFlagKeepSideSheetOpenBesideMenu
local FFlagUnibarCapturesToggle = require(Chrome.Flags.FFlagUnibarCapturesToggle)

local Chrome2 = require(CorePackages.Workspace.Packages.Chrome)
local SideSheetOpenBehavior = Chrome2.Enums.SideSheetOpenBehavior
local SideSheetPlacement = Chrome2.Enums.SideSheetPlacement

local Available = Service.AvailabilitySignal.Available
local initialAvailability
if StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.All) or StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.Captures) then
	initialAvailability = Service.AvailabilitySignal.Available
else
	initialAvailability = Service.AvailabilitySignal.Unavailable
end

local cloudClientService
if FFlagUseUIOverlayForCloudPlay and FFlagAllowGrayUnsupportedFeatures then
	cloudClientService = InExperienceCloudPlay.getCloudClientService()
end

local isCloudClient = cloudClientService ~= nil and cloudClientService.IsCloudClient

local function showUnsupportedSnackbar()
	InExperienceCloudPlay.showUnsupportedFeatureSnackbar("Captures")
end

local mappedSignal = MappedSignal.new(CapturesApp.onIsActiveChanged, function()
	return CapturesApp.getIsActive()
end)

local result = Service:register({
	initialAvailability = initialAvailability,
	id = "camera_entrypoint",
	label = "Feature.SettingsHub.Label.Captures",
	sideSheetPlacement = SideSheetPlacement.BelowFold,
	sideSheetOpenBehavior = if FFlagKeepSideSheetOpenBesideMenu then SideSheetOpenBehavior.CloseSheet else nil,
	activated = function(_)
		CapturesApp.onToggleActivationFromChrome()
	end,
	disabledActivated = if isCloudClient then showUnsupportedSnackbar else nil,
	isActivated = mappedSignal,
	isDisabled = if isCloudClient then true else nil,
	components = {
		Icon = function(_)
			return CommonIcon("icons/controls/cameraOff", "icons/controls/cameraOn", mappedSignal)
		end,
	},
})

ChromeUtils.setCoreGuiAvailability(result, Enum.CoreGuiType.Captures)

if FFlagEnableConsoleExpControls and not isCloudClient then
	local result2 = CapturesPolicy.PolicyImplementation.read()

	local eligibleForCapturesFeature
	if result2 then
		eligibleForCapturesFeature = CapturesPolicy.Mapper(result2).eligibleForCapturesFeature()
	else
		eligibleForCapturesFeature = false
	end

	if not eligibleForCapturesFeature then
		result.availability:forceUnavailable()
	end
end

if FFlagUnibarCapturesToggle then
	local availability = result.availability
	local result2 = Service:register({
		initialAvailability = availability:get(),
		id = "captures_unibar_toggle",
		label = "Feature.SettingsHub.Label.Captures",
		sideSheetPlacement = SideSheetPlacement.None,
		activated = function(_)
			CapturesApp.onToggleActivationFromChrome()
		end,
		disabledActivated = if isCloudClient then showUnsupportedSnackbar else nil,
		isActivated = mappedSignal,
		isDisabled = if isCloudClient then true else nil,
		components = {
			Icon = function(_)
				return CommonIcon("PhotoCamera", nil, mappedSignal)
			end,
		},
	})

	availability:connect(function()
		result2.availability:set(availability:get())
	end)
end

return result