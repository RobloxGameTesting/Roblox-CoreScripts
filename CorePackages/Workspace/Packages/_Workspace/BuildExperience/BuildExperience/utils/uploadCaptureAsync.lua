local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Promise = require(parent.Promise)

local CreatorAgentChat = require(parent.DataHydration.CreatorAgentChat)
local Debug = CreatorAgentChat.debug

local CaptureService = game:GetService("CaptureService")

local assetIds = {}

local function uploadCaptureAsync(key)
	local success, result = pcall(function()
		return game:GetEngineFeature("CaptureServiceStartUploadCoreScriptBypass")
	end)
	if not success or result ~= true then
		return Promise.reject("Capture upload is not supported on this platform")
	end

	local assetId = assetIds[key]
	if assetId then
		return Promise.resolve({ assetId = assetId })
	end

	Debug.log("info", "capture_upload starting")

	return Promise.new(function(resolve, reject)
		local success, result, v = pcall(function()
			return CaptureService:StartUploadCaptureAsync(key)
		end)

		if not success then
			Debug.log("warn", "capture_upload start failed", { error = tostring(result) })
			reject(`Failed to start capture upload: {result}`)
			return
		end

		if result ~= Enum.UploadCaptureResult.Success then
			Debug.log("warn", "capture_upload rejected", { status = tostring(result) })
			reject(`Upload rejected: {tostring(result)}`)
			return
		end

		for _ = 1, 30 do
			task.wait(2)

			local success2, result2, assetId = pcall(function()
				return CaptureService:CheckUploadCaptureStatusAsync(v)
			end)

			if not success2 then
				Debug.log("warn", "capture_upload poll error", { error = tostring(result2) })
				reject(`Upload poll error: {result2}`)
				return
			end

			if result2 == Enum.UploadCaptureResult.Success then
				Debug.log("info", "capture_upload succeeded", { assetId = assetId })
				assetIds[key] = assetId
				resolve({ assetId = assetId })
				return
			elseif result2 ~= Enum.UploadCaptureResult.UploadPending then
				Debug.log("warn", "capture_upload failed", { status = tostring(result2) })
				reject(`Upload failed: {tostring(result2)}`)
				return
			end
		end

		reject("Upload timed out")
	end)
end

return uploadCaptureAsync