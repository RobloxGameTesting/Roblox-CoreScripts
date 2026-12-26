-- never runs, left out: :Disconnect()
local Chrome = script:FindFirstAncestor("Chrome")

local CorePackages = game:GetService("CorePackages")
local React = require(CorePackages.Packages.React)
local Service = require(Chrome.Service)
local ChromeUtils = require(Chrome.ChromeShared.Service.ChromeUtils)
local VideoCaptureService = game:GetService("VideoCaptureService")
local FaceAnimatorService = game:GetService("FaceAnimatorService")
local SocialService = game:GetService("SocialService")
local StarterGui = game:GetService("StarterGui")
local CommonIcon = require(Chrome.Integrations.CommonIcon)
local MappedSignal = ChromeUtils.MappedSignal

local CoreGui = game:GetService("CoreGui")
local RobloxGui = CoreGui:WaitForChild("RobloxGui")

local TopBar = RobloxGui.Modules.TopBar
local Constants = require(TopBar.Constants)
local topBarHeight = Constants.ApplyDisplayScale(Constants.TopBarHeight)

local selfieView = Chrome.Parent.SelfieView
local GetFFlagChromeSelfViewIgnoreCoreGui = require(Chrome.Flags.GetFFlagChromeSelfViewIgnoreCoreGui)

local Chrome2 = require(CorePackages.Workspace.Packages.Chrome)
local SideSheetOpenBehavior = Chrome2.Enums.SideSheetOpenBehavior
local SideSheetPlacement = Chrome2.Enums.SideSheetPlacement

local Flags = require(Chrome.ChromeShared.Flags)
local FFlagTokenizeUnibarConstantsWithStyleProvider = Flags.FFlagTokenizeUnibarConstantsWithStyleProvider

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagEnableConsoleExpControls = SharedFlags.FFlagEnableConsoleExpControls
local FFlagUseUIOverlayForCloudPlay = SharedFlags.FFlagUseUIOverlayForCloudPlay
local FFlagAllowGrayUnsupportedFeatures = SharedFlags.FFlagAllowGrayUnsupportedFeatures
local InExperienceCloudPlay = require(CorePackages.Workspace.Packages.InExperienceCloudPlay)
local FFlagKeepSideSheetOpenBesideMenu = SharedFlags.FFlagKeepSideSheetOpenBesideMenu

local module = require(selfieView)
local FaceChatUtils = require(selfieView.Utils.FaceChatUtils)
local SizingUtils = require(selfieView.Utils.SizingUtils)
local SelfieViewPolicy = require(selfieView.Utils.SelfieViewPolicy)
local AvailabilitySignalState = require(Chrome.ChromeShared.Service.ChromeUtils).AvailabilitySignalState
local WindowSizeSignal = require(Chrome.ChromeShared.Service.WindowSizeSignal)
local UnibarStyle = require(CorePackages.Workspace.Packages.Chrome).UnibarStyle

local ViewportUtil = require(Chrome.ChromeShared.Service.ViewportUtil)
local size = SizingUtils.getSize(ViewportUtil.screenSize:get(), false)
local windowSizeSignal = WindowSizeSignal.new(size.X, size.Y)
local UnibarConstants = require(Chrome.ChromeShared.Unibar.Constants)

local FFlagSelfieViewUseExtractedModules = require(RobloxGui.Modules.Flags.FFlagSelfieViewUseExtractedModules)
local getSelfieViewAvailability = require(selfieView.Utils.getSelfieViewAvailability)
local getSelfViewCornerPosition = require(selfieView.Utils.getSelfViewCornerPosition)

local analytics = require(RobloxGui.Modules.SelfView.Analytics).new()

local SELFIE_VIEW_ID = UnibarConstants.SELFIE_VIEW_ID

local cloudClientService
if FFlagUseUIOverlayForCloudPlay and FFlagAllowGrayUnsupportedFeatures then
	cloudClientService = InExperienceCloudPlay.getCloudClientService()
end

local isCloudClient = cloudClientService ~= nil and cloudClientService.IsCloudClient

local function showUnsupportedSnackbar()
	InExperienceCloudPlay.showUnsupportedFeatureSnackbar("SelfView")
end

local mappedSignal = MappedSignal.new(Service:onIntegrationStatusChanged(), function()
	return Service:isWindowOpen(SELFIE_VIEW_ID)
end)

local result = Service:register({
	id = SELFIE_VIEW_ID,
	label = "CoreScripts.TopBar.SelfViewLabel",

	sideSheetPlacement = SideSheetPlacement.BelowFold,
	sideSheetOpenBehavior = if FFlagKeepSideSheetOpenBesideMenu then SideSheetOpenBehavior.CloseSheet else nil,

	windowSize = windowSizeSignal,
	windowDefaultOpen = false,
	initialAvailability = AvailabilitySignalState.Unavailable,
	persistWindowState = not isCloudClient,
	activated = function()
		Service:toggleWindow(SELFIE_VIEW_ID)
	end,
	disabledActivated = if isCloudClient then showUnsupportedSnackbar else nil,
	isActivated = mappedSignal,
	isDisabled = if isCloudClient then true else nil,
	draggable = true,
	cachePosition = true,
	components = {
		Icon = function(_)
			local ICON_SIZE
			if FFlagTokenizeUnibarConstantsWithStyleProvider then
				ICON_SIZE = UnibarStyle.use().ICON_SIZE
			else
				ICON_SIZE = UnibarConstants.ICON_SIZE
			end

			return React.createElement(
				"Frame",
				{
					Size = UDim2.new(0, ICON_SIZE, 0, ICON_SIZE),
					BackgroundTransparency = 1,
				},
				{
					CommonIcon("icons/controls/selfieOff", "icons/controls/selfie", mappedSignal),
					CameraStatusDot = if module.useCameraOn() and not Service:isWindowOpen(SELFIE_VIEW_ID)
						then React.createElement(module.CameraStatusDot, {
							Position = UDim2.fromScale(0.8, 0.7),
							ZIndex = 2,
						})
						else nil,
				},
				{}
			)
		end,
		Window = function(_)
			local dragConnection = Service:dragConnection(SELFIE_VIEW_ID)
			return React.createElement(module.Window, {
				id = SELFIE_VIEW_ID,
				windowSize = windowSizeSignal,
				isDraggedOut = dragConnection ~= nil and dragConnection.connection ~= nil,
			}, {})
		end,
	},
})

ViewportUtil.screenSize:connect(function(p)
	if not Service:isWindowOpen(SELFIE_VIEW_ID) then
		local size = SizingUtils.getSize(p, windowSizeSignal:getIsLarge())
		windowSizeSignal:requestSize(size.X, size.Y)
	end
end, true)

local function fn()
	local coreGuiEnabled = StarterGui:GetCoreGuiEnabled(Enum.CoreGuiType.SelfView)
	if FFlagSelfieViewUseExtractedModules then
		local fFlagChromeSelfViewIgnoreCoreGui = GetFFlagChromeSelfViewIgnoreCoreGui()

		if not fFlagChromeSelfViewIgnoreCoreGui and not coreGuiEnabled and FaceChatUtils.isCameraOn() then
			FaceChatUtils.toggleVideoAnimation()
		end
		local selfieViewAvailability = getSelfieViewAvailability({
			coreGuiEnabled = coreGuiEnabled,
			ignoreCoreGui = fFlagChromeSelfViewIgnoreCoreGui,
			isUnsupportedInCloudPlay = isCloudClient,
			permissions = if (fFlagChromeSelfViewIgnoreCoreGui or coreGuiEnabled) and not isCloudClient
				then FaceChatUtils.getPermissions()
				else nil,
		})

		if selfieViewAvailability == "available" then
			result.availability:available()
		else
			result.availability:unavailable()
		end
		return
	end

	if not GetFFlagChromeSelfViewIgnoreCoreGui() and not coreGuiEnabled then
		if FaceChatUtils.isCameraOn() then
			FaceChatUtils.toggleVideoAnimation()
		end
		result.availability:unavailable()
		return
	end

	if isCloudClient then
		result.availability:available()
		return
	end

	local permissions = FaceChatUtils.getPermissions()

	local placeCamEnabled = permissions.placeCamEnabled or permissions.placeMicEnabled
	local userCamEligible = permissions.userCamEligible or permissions.userMicEligible
	if not placeCamEnabled or not userCamEligible then
		result.availability:unavailable()
		return
	end

	result.availability:available()
end

local function fn2() -- 1 equivalent call inferred from this helper
	local permissions = FaceChatUtils.getPermissions()
	analytics:reportExperienceSettings(true, permissions.placeCamEnabled, permissions.placeMicEnabled)
	analytics:reportUserAccountSettings(permissions.userCamEnabled, permissions.userMicEnabled)
end

if FFlagEnableConsoleExpControls and not isCloudClient then
	local result2 = SelfieViewPolicy.PolicyImplementation.read()

	local eligibleForSelfieViewFeature
	if result2 then
		eligibleForSelfieViewFeature = SelfieViewPolicy.Mapper(result2).eligibleForSelfieViewFeature()
	else
		eligibleForSelfieViewFeature = false
	end

	if not eligibleForSelfieViewFeature then
		result.availability:forceUnavailable()
	end
end

if game:GetEngineFeature("VideoCaptureService") then
	fn()
	VideoCaptureService.Started:Connect(fn)
	VideoCaptureService.Stopped:Connect(fn)
	VideoCaptureService.DevicesChanged:Connect(fn)
	FaceAnimatorService:GetPropertyChangedSignal("VideoAnimationEnabled"):Connect(fn)
	FaceAnimatorService:GetPropertyChangedSignal("AudioAnimationEnabled"):Connect(fn)
	fn2() -- inferred equivalent call
end

StarterGui.CoreGuiChangedSignal:Connect(fn)

if game:GetEngineFeature("EnableSelfViewToggleApi") then
	local _selfViewVisibleConnection = SocialService.SelfViewVisible:Connect(function(selfViewPosition)
		if isCloudClient then
			return
		end
		local screenSideOffset = Constants.ApplyDisplayScale(Constants.ScreenSideOffset)

		if not Service:isWindowOpen(SELFIE_VIEW_ID) then
			local windowSize = windowSizeSignal:get()
			local screenSize = ViewportUtil.screenSize:get()
			local v

			if FFlagSelfieViewUseExtractedModules then
				v = getSelfViewCornerPosition(selfViewPosition, {
					screenSize = screenSize,
					windowSize = windowSize,
					topBarHeight = topBarHeight,
					screenSideOffset = screenSideOffset,
					windowPadding = UnibarConstants.WINDOW_DEFAULT_PADDING,
				})
			elseif selfViewPosition == Enum.SelfViewPosition.TopLeft then
				v = UDim2.fromOffset(screenSideOffset, UnibarConstants.WINDOW_DEFAULT_PADDING)
			elseif selfViewPosition == Enum.SelfViewPosition.TopRight then
				v = UDim2.fromOffset(
					screenSize.X - (windowSize.X.Offset + screenSideOffset),
					UnibarConstants.WINDOW_DEFAULT_PADDING
				)
			elseif selfViewPosition == Enum.SelfViewPosition.BottomLeft then
				v = UDim2.fromOffset(
					screenSideOffset,
					screenSize.Y - (topBarHeight + windowSize.Y.Offset + UnibarConstants.WINDOW_DEFAULT_PADDING)
				)
			elseif selfViewPosition == Enum.SelfViewPosition.BottomRight then
				v = UDim2.fromOffset(
					screenSize.X - (windowSize.X.Offset + screenSideOffset),
					screenSize.Y - (topBarHeight + windowSize.Y.Offset + UnibarConstants.WINDOW_DEFAULT_PADDING)
				)
			end

			Service:toggleWindow(SELFIE_VIEW_ID)
			if v then
				Service:updateWindowPosition(SELFIE_VIEW_ID, v)
			end
		end
	end)
	local _selfViewHiddenConnection = SocialService.SelfViewHidden:Connect(function()
		if Service:isWindowOpen(SELFIE_VIEW_ID) then
			Service:toggleWindow(SELFIE_VIEW_ID)
		end
	end)
end

return result