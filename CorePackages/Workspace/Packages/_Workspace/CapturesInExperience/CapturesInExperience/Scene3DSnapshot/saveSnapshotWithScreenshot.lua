local Package = script.Parent.Parent

local captureSnapshotTree = require(script.Parent.captureSnapshotTree)
local CaptureType = require(Package.Enums.CaptureType)

local FIntCapturesInExpScene3DSnapshotSaveTimeoutSeconds = require(Package.Flags.FIntCapturesInExpScene3DSnapshotSaveTimeoutSeconds)
local getCaptureObject = require(Package.Utils.getCaptureObject)
local storeFaceExpressions = require(script.Parent.storeFaceExpressions).storeFaceExpressions
local TriggerSourceType = require(Package.Enums.TriggerSourceType)
local Types = require(Package.Types)

local CaptureService = require(Package.Services.CaptureService)

local dict = {}
local captureSavedInternalConnection

local function stopListeningIfIdle() -- 2 equivalent calls inferred from this helper
	if next(dict) == nil and captureSavedInternalConnection ~= nil then
		captureSavedInternalConnection:Disconnect()
		captureSavedInternalConnection = nil
	end
end

local function isScreenshotSave(p, captureObject): boolean -- 1 equivalent call inferred from this helper
	if captureObject ~= nil then
		return captureObject.CaptureType == Enum.CaptureType.Screenshot
	end
	return p.type == CaptureType.Screenshot
end

local function getSaveCaptureId(p) -- 1 equivalent call inferred from this helper
	if typeof(p) ~= "table" then
		return nil
	end
	local captureId = p.captureId
	return if typeof(captureId) == "number" then captureId else nil
end

local function onCaptureSaved(p, options)
	if options ~= TriggerSourceType.UserSave then
		return
	end
	local saveCaptureId = getSaveCaptureId(p) -- inferred equivalent call
	if saveCaptureId == nil then
		return
	end
	local fn = dict[saveCaptureId]
	if fn == nil then
		return
	end
	local captureObject = getCaptureObject(p)
	if not isScreenshotSave(p, captureObject) then -- inferred equivalent call
		return
	end
	dict[saveCaptureId] = nil
	stopListeningIfIdle() -- inferred equivalent call
	fn(captureObject)
end

local function waitForScreenshot(key: number, callback) -- 1 equivalent call inferred from this helper
	dict[key] = callback
	if captureSavedInternalConnection == nil then
		captureSavedInternalConnection = CaptureService.CaptureSavedInternal:Connect(onCaptureSaved)
	end
end

local function stopWaitingForScreenshot(key: number, callback): boolean -- 2 equivalent calls inferred from this helper
	if dict[key] ~= callback then
		return false
	end
	dict[key] = nil
	stopListeningIfIdle() -- inferred equivalent call
	return true
end

local function destroyRoots(object) -- 2 equivalent calls inferred from this helper
	for _, root in object:GetRoots() do
		root:Destroy()
	end
end

local function attachToScreenshot(object, p)
	local success, result = pcall(function()
		for _, root in object:GetRoots() do
			storeFaceExpressions(root)
		end
		CaptureService:AttachSnapshotAsync(p, object, {})
	end)
	if not success then
		warn("AttachSnapshotAsync failed with error:", result)
	end
	destroyRoots(object) -- inferred equivalent call
end

local function listen(p: number)
	local flag = false
	local v
	local flag2 = false
	local v2

	local function saveWhenReady() -- 2 equivalent calls inferred from this helper
		local object = v2
		if not flag or not flag2 or object == nil then
			return
		end
		v2 = nil
		local v3 = v
		if v3 == nil then
			destroyRoots(object) -- inferred equivalent call
		else
			task.spawn(attachToScreenshot, object, v3)
		end
	end

	local function settleScreenshot(p) -- 1 equivalent call inferred from this helper
		if flag then
			return
		end
		flag = true
		v = p
		saveWhenReady() -- inferred equivalent call
	end
	waitForScreenshot(p, settleScreenshot) -- inferred equivalent call

	task.delay(FIntCapturesInExpScene3DSnapshotSaveTimeoutSeconds, function()
		if stopWaitingForScreenshot(p, settleScreenshot) then -- inferred equivalent call
			if v2 ~= nil or not flag2 then
				warn(`Screenshot was not saved within {FIntCapturesInExpScene3DSnapshotSaveTimeoutSeconds}s; dropping its 3D snapshot`)
			end
			settleScreenshot(nil) -- inferred equivalent call
		end
	end)

	return {
		attach = function(p2)
			if flag2 then
				return
			end
			flag2 = true
			if p2 == nil then
				stopWaitingForScreenshot(p, settleScreenshot) -- inferred equivalent call
			else
				v2 = p2
				saveWhenReady() -- inferred equivalent call
			end
		end,
	}
end

return {
	listen = listen,
	SCREENSHOT_SAVE_TIMEOUT_SECONDS = FIntCapturesInExpScene3DSnapshotSaveTimeoutSeconds,
}