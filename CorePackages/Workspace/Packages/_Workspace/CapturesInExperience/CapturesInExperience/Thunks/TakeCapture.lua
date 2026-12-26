local Package = script.Parent.Parent
local parent = Package.Parent

local GuiService = game:GetService("GuiService")
local HttpService = game:GetService("HttpService")
local UserInputService = game:GetService("UserInputService")

local CaptureService = require(Package.Services.CaptureService)
local canCreateMoments = require(Package.Utils.canCreateMoments)
local captureGenerations = require(Package.Utils.captureGenerations)
local captureSnapshotTree = require(Package.Scene3DSnapshot.captureSnapshotTree).captureSnapshotTree
local CapturesToastType = require(Package.Enums.CapturesToastType)
local CheckMomentsEligibility = require(Package.Thunks.CheckMomentsEligibility)
local Constants = require(Package.Constants)
local getAvatarAssets = require(Package.Utils.getAvatarAssets)
local getScreenshotHud = require(Package.Utils.getScreenshotHud)
local getUserMetadata = require(Package.Utils.getUserMetadata)
local isEligibleForMoments = require(Package.Utils.isEligibleForMoments)
local IXPServiceWrapper = require(parent.IXPServiceWrapper).IXPServiceWrapper
local logCaptureEndLayerExposure = require(Package.Utils.logCaptureEndLayerExposure)
local LogCaptureEndExposureWhenEligible = require(Package.Thunks.LogCaptureEndExposureWhenEligible)
local OverlayActivated = require(Package.Actions.OverlayActivated)
local OverlayDeactivated = require(Package.Actions.OverlayDeactivated)
local OverlayFlashActivated = require(Package.Actions.OverlayFlashActivated)
local OverlayFlashDeactivated = require(Package.Actions.OverlayFlashDeactivated)
local pendingCaptureToastAction = require(Package.Utils.pendingCaptureToastAction)
local removeCoreUI = require(Package.Utils.removeCoreUI)
local saveSnapshotWithScreenshot = require(Package.Scene3DSnapshot.saveSnapshotWithScreenshot)
local ToastTriggered = require(Package.Actions.ToastTriggered)
local Types = require(Package.Types)

local FStringSocialCaptureTakenIXPLayer = require(parent.SharedFlags).FStringSocialCaptureTakenIXPLayer
local FFlagBuildExperienceInGameCaptureToChat = require(parent.SharedFlags).FFlagBuildExperienceInGameCaptureToChat
local FFlagMomentsCaptureEndIxpEnabled = require(Package.Flags.FFlagMomentsCaptureEndIxpEnabled)

local FFlagCapturesInExpAttachScene3DSnapshot = require(Package.Flags.FFlagCapturesInExpAttachScene3DSnapshot)

local FFlagCapturesInExpLazyMomentsEligibility = require(Package.Flags.FFlagCapturesInExpLazyMomentsEligibility)

local defineFastFlag = game:DefineFastFlag("DebugAPPEXP4747B", false)

local function saveScreenshotCapture(json: string?) -- 1 equivalent call inferred from this helper
	if FFlagCapturesInExpAttachScene3DSnapshot then
		local v
		if json == nil then
			v = CaptureService:SaveScreenshotCaptureWithId()
		else
			v = CaptureService:SaveScreenshotCaptureWithId(json)
		end
		return saveSnapshotWithScreenshot.listen(v)
	end
	if json == nil then
		CaptureService:SaveScreenshotCapture()
	else
		CaptureService:SaveScreenshotCapture(json)
	end
	return nil
end

local function hideGui(p) -- 2 equivalent calls inferred from this helper
	if GuiService:GetGuiIsVisible(p) then
		GuiService:ToggleGuiIsVisibleForCaptures(p)
	end
end

local function showGui(p) -- 2 equivalent calls inferred from this helper
	if not GuiService:GetGuiIsVisible(p) then
		GuiService:ToggleGuiIsVisibleForCaptures(p)
	end
end

local function hidePlayerGui() -- 1 equivalent call inferred from this helper
	if GuiService:GetGuiIsVisible(Enum.GuiType.Custom) then
		GuiService:ToggleGuiIsVisibleForCaptures(Enum.GuiType.Custom)
	end
end

local function showPlayerGui() -- 1 equivalent call inferred from this helper
	if not GuiService:GetGuiIsVisible(Enum.GuiType.Custom) then
		GuiService:ToggleGuiIsVisibleForCaptures(Enum.GuiType.Custom)
	end
end

return function(p)
	return function(object)
		local flag = false
		local flag2 = false

		if FFlagBuildExperienceInGameCaptureToChat then
			pendingCaptureToastAction.set(if p then p.toastAction else nil)
		end

		object:dispatch(ToastTriggered(CapturesToastType.None))

		local result
		if FFlagCapturesInExpLazyMomentsEligibility then
			result = captureGenerations.startScreenshot()

			if canCreateMoments() then
				object:dispatch(CheckMomentsEligibility(game.GameId))
			end
		end

		local overrideMouseIconBehavior = UserInputService.OverrideMouseIconBehavior
		UserInputService.OverrideMouseIconBehavior = Enum.OverrideMouseIconBehavior.ForceHide

		local screenshotHud = getScreenshotHud()

		if not defineFastFlag and (not screenshotHud or screenshotHud.HidePlayerGuiForCaptures) then
			hidePlayerGui() -- inferred equivalent call
			flag2 = true
		end

		local fn
		if not defineFastFlag then
			if not screenshotHud or screenshotHud.HideCoreGuiForCaptures then
				fn = removeCoreUI()
				flag = true
			end

			hideGui(Enum.GuiType.CustomBillboards) -- inferred equivalent call
			hideGui(Enum.GuiType.PlayerNameplates) -- inferred equivalent call
		end

		object:dispatch(OverlayActivated())

		CaptureService:OnCaptureBegan()

		task.wait(0.1)

		local avatarAssets = getAvatarAssets()
		local userMetadata = getUserMetadata()

		local v
		if next(avatarAssets) == nil and next(userMetadata) == nil then
			v = saveScreenshotCapture(nil) -- inferred equivalent call
		else
			v = saveScreenshotCapture(HttpService:JSONEncode({
				avatarItems = if next(avatarAssets) ~= nil then avatarAssets else nil,
				userMetadata = if next(userMetadata) ~= nil then userMetadata else nil,
			}))
		end

		task.wait()

		object:dispatch(OverlayFlashActivated())

		if FFlagCapturesInExpAttachScene3DSnapshot and v ~= nil then
			for _ = 1, 2 do
				task.wait()
			end

			local success, result2 = pcall(captureSnapshotTree)
			if not success then
				warn("captureSnapshotTree failed with error:", result2)
				result2 = nil
			end
			v.attach(result2)
		end

		task.wait(0.5)

		CaptureService:OnCaptureEnded()

		object:dispatch(OverlayFlashDeactivated())
		object:dispatch(OverlayDeactivated())

		UserInputService.OverrideMouseIconBehavior = overrideMouseIconBehavior

		if flag2 then
			showPlayerGui() -- inferred equivalent call
		end

		if flag then
			fn()
		end

		showGui(Enum.GuiType.CustomBillboards) -- inferred equivalent call
		showGui(Enum.GuiType.PlayerNameplates) -- inferred equivalent call

		IXPServiceWrapper:LogUserLayerExposure(FStringSocialCaptureTakenIXPLayer)

		if FFlagCapturesInExpLazyMomentsEligibility then
			if FFlagMomentsCaptureEndIxpEnabled then
				object:dispatch(LogCaptureEndExposureWhenEligible(result))
			end
		elseif
			FFlagMomentsCaptureEndIxpEnabled
			and isEligibleForMoments(object:getState()[Constants.RoduxKey].MomentsEligibility)
		then
			logCaptureEndLayerExposure()
		end
	end
end