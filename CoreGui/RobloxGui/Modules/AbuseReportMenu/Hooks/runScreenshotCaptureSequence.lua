local AbuseReportMenu = script:FindFirstAncestor("AbuseReportMenu")

local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")
local RunService = game:GetService("RunService")

local Types = require(AbuseReportMenu.Components.Types)

local SharedFlags = require(CorePackages.Workspace.Packages.SharedFlags)
local FFlagIEMTabFocusNav = SharedFlags.FFlagIEMTabFocusNav

local TnSAvatarIdentification = require(CorePackages.Workspace.Packages.TnSAvatarIdentification)
local TnSAdIdentification = require(CorePackages.Workspace.Packages.TnSAdIdentification)
local ScreenshotManager = require(CorePackages.Workspace.Packages.TnSScreenshot).ScreenshotManager

local AvatarIdentification = TnSAvatarIdentification.AvatarIdentification
local AdIdentification = TnSAdIdentification.AdIdentification

local defineFastInt = game:DefineFastInt("AbuseReportMenuScreenshotReduceMotionWaitFrames", 20)
local defineFastInt2 = game:DefineFastInt("AbuseReportMenuScreenshotWaitFrames", 10)

local UserGameSettings = UserSettings():GetService("UserGameSettings")

local function defaultGetWaitFrames() -- 1 equivalent call inferred from this helper
	if UserGameSettings.ReducedMotion then
		return defineFastInt
	end
	return defineFastInt2
end

local function defaultGetWaitTime()
	return defaultGetWaitFrames() / 60 -- inferred equivalent call
end

local function defaultDeps()
	return {
		takeScreenshot = function(onScreenshotUploaded)
			return ScreenshotManager:TakeScreenshotWithCallback(onScreenshotUploaded)
		end,
		getVisibleAvatars = function()
			return AvatarIdentification.getVisibleAvatars()
		end,
		getVisibleAds = function()
			return AdIdentification.getVisibleAds()
		end,
		runService = RunService,
		getWaitFrames = defaultGetWaitFrames,
		getWaitTime = defaultGetWaitTime,
	}
end

local function runIdentification(p) -- 1 equivalent call inferred from this helper
	local visibleAvatars, avatarIDStats = p.getVisibleAvatars()
	local visibleAds, adIDStats = p.getVisibleAds()
	return {
		identifiedAvatars = visibleAvatars,
		identifiedAds = visibleAds,
		avatarIDStats = avatarIDStats,
		adIDStats = adIDStats,
	}
end

local function runScreenshotCaptureSequence(data, options)
	local v = options or defaultDeps()

	local selectedCoreObject
	if FFlagIEMTabFocusNav then
		selectedCoreObject = GuiService.SelectedCoreObject
	end

	data.hide()

	local count = 0
	local startTime = os.clock()
	local flag = false

	local heartbeatConnection
	heartbeatConnection = v.runService.Heartbeat:Connect(function()
		if not flag and count >= 1 then
			flag = true
			v.takeScreenshot(data.onScreenshotUploaded)
			data.onScreenshotTaken()
			data.onIdentificationCompleted(runIdentification(v)) -- inferred equivalent call
		end

		local flag2 = count >= v.getWaitFrames()
		local flag3 = os.clock() - startTime >= v.getWaitTime()
		if flag and flag2 and flag3 then
			heartbeatConnection:Disconnect()
			data.show()
			if FFlagIEMTabFocusNav and selectedCoreObject and selectedCoreObject:IsDescendantOf(game) then
				GuiService.SelectedCoreObject = selectedCoreObject
			end
			data.onCaptureEnd()
			return
		end

		count += 1
	end)
end

return runScreenshotCaptureSequence