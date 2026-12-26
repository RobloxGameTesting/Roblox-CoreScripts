local TnSScreenshot = script:FindFirstAncestor("TnSScreenshot")
local parent = TnSScreenshot.Parent

local GetFFlagEnableInAppBugReporting = require(parent.SharedFlags).GetFFlagEnableInAppBugReporting

local function fn() -- 1 equivalent call inferred from this helper
	return game:GetEngineFeature("ReportAnythingScreenshot")
		and game:GetEngineFeature("ReportAnythingScreenshotUploadedSignal")
end

local ScreenshotManager = {}
ScreenshotManager.__index = ScreenshotManager

local list = {}
local list2 = {}

local flag = false

local _ = { RAABTestReason = "RAABTest" }

local function fn2(SafetyService)
	SafetyService.ScreenshotUploaded:Connect(function(index, p)
		local item = list[index]
		if not item then
			return
		end

		item(p)
		table.remove(list, index)
	end)
	SafetyService.ScreenshotContentReady:Connect(function(index, p)
		local item = list2[index]
		if not item then
			return
		end

		item(p)
		table.remove(list2, index)
	end)
	flag = true
end

function ScreenshotManager:TakeScreenshotWithCallback(callback, callback2, p: string?): boolean
	if not fn() then -- inferred equivalent call
		return false
	end

	local SafetyService = game:GetService("SafetyService")
	local registerContent = if callback2 ~= nil then 1 else 0

	local key = SafetyService:TakeScreenshot({
		registerContent = registerContent,
		reason = GetFFlagEnableInAppBugReporting() and p or "RAABTest",
	})

	list[key] = callback
	list2[key] = callback2
	if not flag then
		fn2(SafetyService)
	end

	return true
end

return ScreenshotManager