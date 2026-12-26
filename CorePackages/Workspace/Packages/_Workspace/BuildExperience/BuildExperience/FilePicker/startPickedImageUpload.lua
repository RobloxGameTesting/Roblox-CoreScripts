local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local AssetUserAuth = require(parent.DataHydration.AssetUserAuth)

local chatTypes = require(BuildExperience.Chat.chatTypes)

local FIntBuildChatPhotoPollIntervalMilliseconds = require(BuildExperience.Flags.FIntBuildChatPhotoPollIntervalMilliseconds)
local FIntBuildChatPhotoPollTimeoutSeconds = require(BuildExperience.Flags.FIntBuildChatPhotoPollTimeoutSeconds)
local FFlagBuildChatAttachmentTelemetry = require(BuildExperience.Flags.FFlagBuildChatAttachmentTelemetry)
local createImageAttachmentAssetAsync = require(script.Parent.createImageAttachmentAssetAsync)
local getPhotoAttachmentFlow = require(script.Parent.getPhotoAttachmentFlow)
local loadPickedImageAsync = require(script.Parent.loadPickedImageAsync)
local readImageContentAsync = require(script.Parent.readImageContentAsync)

local v = { status = "Cancelled" }

local function getOperationId(p) -- 1 equivalent call inferred from this helper
	return string.match(p.path, "operations/(.+)$") or p.path
end

local function startPickedImageUpload(instance, p, callback)
	local assetUserAuthStore = AssetUserAuth.getAssetUserAuthStore()
	local v2 = {
		intervalSeconds = FIntBuildChatPhotoPollIntervalMilliseconds / 1000,
		timeoutSeconds = FIntBuildChatPhotoPollTimeoutSeconds,
	}

	local flag = false
	local isUploadFailed = false
	local durations = {}

	local content
	local mimeType = ""
	local v3
	local flag2 = false
	local assetId
	local fn
	local v4 = if FFlagBuildChatAttachmentTelemetry then nil else nil
	local text = if FFlagBuildChatAttachmentTelemetry then nil else nil
	local count = 0

	local flag3 = false

	local function fail(err, p)
		flag3 = true
		isUploadFailed = err == "UploadFailed" or err == "ModerationTimedOut"
		callback({
			status = "Failed",
			error = err,
			durations = table.clone(durations),
			assetId = if FFlagBuildChatAttachmentTelemetry then assetId else nil,
			attempt = if FFlagBuildChatAttachmentTelemetry then count else nil,
			details = if FFlagBuildChatAttachmentTelemetry then p else nil,
		})
	end

	local function createAssetAsync(p)
		local v5 = if flag2 then v3 else nil
		if v5 ~= nil then
			local success, result = assetUserAuthStore.refreshOperation(getOperationId(v5)):await() -- inferred equivalent call
			if flag then
				return v
			end

			if not success or result == nil then
				return { status = "Failed", error = "UploadFailed" }
			end
			if result.done and result.error ~= nil then
				v3 = nil
			end
		end

		local v6
		local v7 = v3
		if v7 ~= nil then
			v6 = v7
		else
			local now = if FFlagBuildChatAttachmentTelemetry then os.clock() else nil
			if FFlagBuildChatAttachmentTelemetry then
				text = "Read"
			end
			local imageContentAsync = readImageContentAsync(p)
			if FFlagBuildChatAttachmentTelemetry then
				durations.readSeconds = (durations.readSeconds or 0) + os.clock() - now
				text = "Upload"
			end
			if flag then
				return v
			end
			if imageContentAsync == nil then
				return { status = "Failed", error = "LoadFailed" }
			end
			local success, result = createImageAttachmentAssetAsync(imageContentAsync, mimeType):await()
			if flag then
				return v
			end
			if not success then
				return { status = "Failed", error = "UploadFailed" }
			end
			v6 = result
			v3 = result
		end

		flag2 = false
		local success, result = assetUserAuthStore.pollUntilDone(v6, v2):await()
		if flag then
			return v
		end
		if not success then
			flag2 = true
			return { status = "Failed", error = "UploadFailed" }
		end
		if result.status ~= "done" then
			return { status = "Failed", error = "UploadFailed" }
		end
		local response = result.operation.response
		local assetId = if response ~= nil then response.assetId else nil
		if assetId == nil then
			v3 = nil
			return { status = "Failed", error = "UploadFailed" }
		end
		return { status = "Created", assetId = tostring(assetId) }
	end

	local function loadAsync()
		local startTime = os.clock()
		local details = if FFlagBuildChatAttachmentTelemetry then nil else nil
		local pickedImageAsync

		if FFlagBuildChatAttachmentTelemetry then
			text = "Load"
			pickedImageAsync, details = loadPickedImageAsync(instance, p, function()
				text = "Compress"
			end)
		else
			pickedImageAsync = loadPickedImageAsync(instance, p)
		end
		instance:Destroy()
		durations.loadSeconds = os.clock() - startTime
		if flag then
			return nil
		end
		if FFlagBuildChatAttachmentTelemetry and details ~= nil then
			durations.compressSeconds = details.compressSeconds
		end
		if pickedImageAsync.status ~= "Success" then
			if FFlagBuildChatAttachmentTelemetry then
				fail(pickedImageAsync.status, details)
			else
				fail(pickedImageAsync.status)
			end
			return nil
		end
		content = pickedImageAsync.content
		mimeType = pickedImageAsync.mimeType
		if FFlagBuildChatAttachmentTelemetry then
			v4 = details
			callback({
				status = "Loaded",
				content = pickedImageAsync.content,
				aspectRatio = pickedImageAsync.aspectRatio,
				details = details,
			})
		else
			callback({
				status = "Loaded",
				content = pickedImageAsync.content,
				aspectRatio = pickedImageAsync.aspectRatio,
			})
		end
		return pickedImageAsync.content
	end

	local function uploadAsync(p)
		local now = os.clock()
		if FFlagBuildChatAttachmentTelemetry then
			text = "Upload"
		end
		local assetAsync = createAssetAsync(p)
		durations.uploadSeconds = (durations.uploadSeconds or 0) + os.clock() - now
		if assetAsync.status == "Cancelled" then
			return nil
		elseif assetAsync.status == "Failed" then
			fail(assetAsync.error)
			return nil
		end
		assetId = assetAsync.assetId
		return assetAsync.assetId
	end

	local function pollModerationAsync(assetId: string)
		local now = os.clock()
		if FFlagBuildChatAttachmentTelemetry then
			text = "Moderation"
		end
		local result = assetUserAuthStore.pollModeration(assetId, v2)
		fn = function()
			result:cancel()
		end
		local success, result2 = result:await()
		fn = nil
		durations.moderationSeconds = (durations.moderationSeconds or 0) + os.clock() - now
		if flag then
			return
		end
		if not success or result2.status == "timed_out" then
			fail("ModerationTimedOut")
		elseif result2.status == "rejected" then
			fail("Rejected")
		elseif result2.status == "failed" then
			fail("UploadFailed")
		else
			flag3 = true
			callback({
				status = "Approved",
				assetId = assetId,
				durations = table.clone(durations),
				details = if FFlagBuildChatAttachmentTelemetry then v4 else nil,
				attempt = if FFlagBuildChatAttachmentTelemetry then count else nil,
			})
		end
	end

	local function run() -- 1 equivalent call inferred from this helper
		local v = content or loadAsync()
		if v == nil then
			return
		end
		local assetId2 = assetId or uploadAsync(v)
		if assetId2 == nil then
			return
		end
		pollModerationAsync(assetId2)
	end

	local function runProtected()
		count += 1
		local thisCount = count
		flag3 = false
		if FFlagBuildChatAttachmentTelemetry then
			durations = {}
		end
		local success, result = pcall(function()
			run() -- inferred equivalent call
		end)
		if success then
			return
		end

		warn(`[BuildExperience] Picked image upload threw: {tostring(result)}`)

		if flag or flag3 or thisCount ~= count then
			return
		end
		if content == nil then
			pcall(function()
				instance:Destroy()
			end)
			fail("LoadFailed")
		else
			fail("UploadFailed")
		end
	end

	task.spawn(runProtected)

	return {
		retry = function()
			if flag or not isUploadFailed then
				return
			end
			isUploadFailed = false
			task.spawn(runProtected)
		end,
		cancel = function()
			flag = true
			isUploadFailed = false
			if fn ~= nil then
				fn()
			end
		end,
		getStep = if FFlagBuildChatAttachmentTelemetry
			then function()
				return text
			end
			else nil,
	}
end

return startPickedImageUpload