local BuildExperience = script:FindFirstAncestor("BuildExperience")

local createComposerDictationTelemetry = require(BuildExperience.Components.Chat.createComposerDictationTelemetry)
local chatTypes = require(BuildExperience.Chat.chatTypes)
local getPasteOutcome = require(BuildExperience.Chat.getPasteOutcome)
local getAttachmentEventParameters = require(script.Parent.getAttachmentEventParameters)
local sendBuildExperienceEvent = require(script.Parent.sendBuildExperienceEvent)
local readTextFileAsync = require(BuildExperience.FilePicker.readTextFileAsync)
local startPickedImageUpload = require(BuildExperience.FilePicker.startPickedImageUpload)

local function findCaptureImage(items, capture) -- 2 equivalent calls inferred from this helper
	for _, item in items do
		if item.capture == capture then
			return item
		end
	end
	return nil
end

local set = { sizeBytes = true, sizeUtf16 = true, encodedSizeBytes = true }

local keys = { "sizeBytes", "sizeUtf16", "encodedSizeBytes", "assetId" }

local function getPickedImageParameters(id: string) -- 2 equivalent calls inferred from this helper
	return getAttachmentEventParameters.forImage({ id = id })
end

local function getMilliseconds(x: number): string -- 2 equivalent calls inferred from this helper
	return tostring(math.max(0, math.round(x * 1000)))
end

local function setMilliseconds(dict, key: string, value: number?) -- 8 equivalent calls inferred from this helper
	if value ~= nil then
		dict[key] = getMilliseconds(value) -- inferred equivalent call
	end
end

local function setNumber(dict, key: string, value: number?) -- 8 equivalent calls inferred from this helper
	if value ~= nil then
		dict[key] = tostring(math.round(value))
	end
end

local function setPickedImageDurations(p, durations)
	local loadSeconds = durations.loadSeconds
	local uploadSeconds = durations.uploadSeconds

	setMilliseconds(p, "loadMs", if loadSeconds ~= nil then loadSeconds - (durations.compressSeconds or 0) else nil) -- inferred equivalent call

	setMilliseconds(p, "compressMs", durations.compressSeconds) -- inferred equivalent call
	setMilliseconds(p, "readMs", durations.readSeconds) -- inferred equivalent call

	setMilliseconds(p, "uploadMs", if uploadSeconds ~= nil then uploadSeconds - (durations.readSeconds or 0) else nil) -- inferred equivalent call

	setMilliseconds(p, "moderationMs", durations.moderationSeconds) -- inferred equivalent call
end

local function setTextFileSize(items, textFileSize) -- 1 equivalent call inferred from this helper
	if textFileSize ~= nil then
		setNumber(items, "sizeBytes", textFileSize.sizeBytes) -- inferred equivalent call
		setNumber(items, "sizeUtf16", textFileSize.sizeUtf16) -- inferred equivalent call
	end
end

local function setPickedImageDetails(state, details)
	if details == nil then
		return
	end
	setNumber(state, "sizeBytes", details.sizeBytes) -- inferred equivalent call
	local encoding = details.encoding
	if encoding == nil then
		return
	end
	local mimeType = encoding.mimeType
	if mimeType ~= nil then
		state.encodedMimeType = mimeType
	end
	setNumber(state, "encodedSizeBytes", encoding.sizeBytes) -- inferred equivalent call
	local resolution = encoding.resolution
	if resolution ~= nil then
		setNumber(state, "encodedWidth", resolution.X) -- inferred equivalent call
		setNumber(state, "encodedHeight", resolution.Y) -- inferred equivalent call
	end
	setNumber(state, "encodeQuality", encoding.quality) -- inferred equivalent call
	setNumber(state, "encodeAttempts", encoding.attempts) -- inferred equivalent call
	state.encodeBudgetUnreachable = tostring(encoding.isBudgetUnreachable)
end

local function createAttachmentTelemetry(callback)
	local fn = callback or os.clock
	local dict = {}

	local attachmentIds = {}

	local function forgetRecord(attachmentId: string) -- 2 equivalent calls inferred from this helper
		dict[attachmentId] = nil
		local index = table.find(attachmentIds, attachmentId)
		if index ~= nil then
			table.remove(attachmentIds, index)
		end
	end

	local function keepRecord(attachmentId: string, p) -- 1 equivalent call inferred from this helper
		forgetRecord(attachmentId) -- inferred equivalent call
		dict[attachmentId] = p
		table.insert(attachmentIds, attachmentId)
		if #attachmentIds > 64 then
			dict[table.remove(attachmentIds, 1)] = nil
		end
	end

	local function getParameters(p)
		local clone = table.clone(p)
		local attachmentId = p.attachmentId
		local v = if attachmentId ~= nil then dict[attachmentId] else nil
		if v ~= nil then
			for k, parameter in v.parameters do
				if clone[k] == nil then
					clone[k] = parameter
				end
			end
		end
		return clone
	end

	local function logAdded(p, parameters, surface, flag: boolean)
		local attachmentId = parameters.attachmentId
		if attachmentId ~= nil then
			keepRecord(attachmentId, { -- inferred equivalent call
				parameters = table.clone(parameters),
				loadingSince = if flag then fn() else nil,
				attempt = 1,
			})
		end
		local clone = table.clone(parameters)
		clone.surface = surface
		sendBuildExperienceEvent("CHAT_ATTACHMENT_ADDED", p, clone)
	end

	local function getRecord(p) -- 6 equivalent calls inferred from this helper
		local attachmentId = p.attachmentId
		return if attachmentId ~= nil then dict[attachmentId] else nil
	end

	local function keepKnownParameters(p, dict) -- 4 equivalent calls inferred from this helper
		local record = getRecord(p) -- inferred equivalent call
		if record == nil then
			return
		end
		for _, key in keys do
			record.parameters[key] = dict[key] or record.parameters[key]
		end
	end

	local function getAttemptParameters(p)
		local record = getRecord(p) -- inferred equivalent call
		return if record ~= nil then { attempt = tostring(record.attempt) } else {}
	end

	local function logLoaded(p, p2, parameters)
		local parameters2 = getParameters(p2)
		for k, parameter in parameters do
			parameters2[k] = parameter
		end

		keepKnownParameters(p2, parameters) -- inferred equivalent call
		local record = getRecord(p2) -- inferred equivalent call
		if record ~= nil then
			record.loadingSince = nil

			record.getLoadingStep = nil
		end
		sendBuildExperienceEvent("CHAT_ATTACHMENT_LOADED", p, parameters2)
	end

	local function logLoadFailed(p, p2, err: string, retryable: boolean, parameters)
		local parameters2 = getParameters(p2)
		if parameters ~= nil then
			for k, parameter in parameters do
				parameters2[k] = parameter
			end
		end
		parameters2.error = err
		parameters2.retryable = tostring(retryable)
		local record = getRecord(p2) -- inferred equivalent call
		if record ~= nil then
			record.loadingSince = nil
		end
		sendBuildExperienceEvent("CHAT_ATTACHMENT_LOAD_FAILED", p, parameters2)
	end

	return {
		logAdded = logAdded,
		logResourceAdded = function(p, p2, value, p3)
			local result = getAttachmentEventParameters.forResource(p2)
			if p3 ~= nil then
				result = getAttachmentEventParameters.withPickedFile(result, p3)
			end
			logAdded(p, result, value or "other", p3 ~= nil)
		end,
		logImageAdded = function(p, p2, value, p3)
			local result = getAttachmentEventParameters.forImage(p2)
			if p3 ~= nil then
				result = getAttachmentEventParameters.withPickedFile(result, p3)
			end
			logAdded(p, result, value or "other", true)
		end,
		logRemoved = function(p, p2, state)
			local parameters = getParameters(p2)
			if state ~= nil then
				parameters.state = state
			end
			local attachmentId = p2.attachmentId
			local v = if attachmentId ~= nil then dict[attachmentId] else nil
			local loadingSince = if v ~= nil then v.loadingSince else nil
			if state == "Loading" and loadingSince ~= nil then
				parameters.loadingMs = getMilliseconds(fn() - loadingSince) -- inferred equivalent call
			end
			local getLoadingStep = if v ~= nil then v.getLoadingStep else nil
			local loadingStep = if state == "Loading" and getLoadingStep ~= nil then getLoadingStep() else nil
			if loadingStep ~= nil then
				parameters.step = loadingStep
			end
			if attachmentId ~= nil then
				forgetRecord(attachmentId) -- inferred equivalent call
			end
			sendBuildExperienceEvent("CHAT_ATTACHMENT_REMOVED", p, parameters)
		end,
		logRetryClick = function(p, p2)
			local record = getRecord(p2) -- inferred equivalent call
			if record ~= nil then
				record.loadingSince = fn()
				record.attempt += 1
			end
			sendBuildExperienceEvent("CHAT_ATTACHMENT_RETRY_CLICK", p, getParameters(p2))
		end,
		logPickedImageUpdate = function(p, id: string, data)
			local pickedImageParameters = getPickedImageParameters(id) -- inferred equivalent call
			if data.status == "Loaded" then
				local state = {}
				setPickedImageDetails(state, data.details)
				keepKnownParameters(pickedImageParameters, state) -- inferred equivalent call
			elseif data.status == "Approved" then
				local v = { assetId = data.assetId, attempt = tostring(data.attempt) }
				setPickedImageDetails(v, data.details)
				setPickedImageDurations(v, data.durations)
				logLoaded(p, pickedImageParameters, v)
			elseif data.status == "Failed" then
				local v = { assetId = data.assetId, attempt = tostring(data.attempt) }
				setPickedImageDurations(v, data.durations)

				setPickedImageDetails(v, data.details)
				keepKnownParameters(pickedImageParameters, v) -- inferred equivalent call
				logLoadFailed(
					p,
					pickedImageParameters,
					data.error,
					chatTypes.isRetryablePickedImageError(data.error),
					v
				)
			end
		end,
		watchPickedImageUpload = function(id: string, getLoadingStep)
			local record = getRecord(getPickedImageParameters(id)) -- inferred equivalent call
			if record ~= nil then
				record.getLoadingStep = getLoadingStep
			end
		end,
		logTextFileSettled = function(path, p, textFileSize, p2: number?)
			local result = getAttachmentEventParameters.forResource(p)
			local loadError = if p.type == "resource" then p.loadError else nil

			local items = { attempt = "1" }
			setMilliseconds(items, "loadMs", p2) -- inferred equivalent call
			setTextFileSize(items, textFileSize) -- inferred equivalent call

			if loadError == nil then
				logLoaded(path, result, items)
			else
				keepKnownParameters(result, items) -- inferred equivalent call

				logLoadFailed(path, result, loadError, false, items)
			end
		end,
		logSent = function(p, options)
			local images = options.images or {}
			local resourceAttachments = options.resourceAttachments or {}
			for _, image in images do
				sendBuildExperienceEvent(
					"CHAT_ATTACHMENT_SENT",
					p,
					getParameters(getAttachmentEventParameters.forImage(image))
				)
			end
			for _, resourceAttachment in resourceAttachments do
				sendBuildExperienceEvent(
					"CHAT_ATTACHMENT_SENT",
					p,
					getParameters(getAttachmentEventParameters.forResource(resourceAttachment))
				)
			end
		end,
		logPreviewOpen = function(p, parameters, previewFrom: string)
			local parameters2 = {}
			if previewFrom == "Composer" then
				parameters2 = getParameters(parameters)
			else
				local isPhoto = parameters.kind == "Photo" or parameters.kind == "Capture"
				for k, parameter in parameters do
					if not (set[k] or isPhoto and k == "attachmentId") then
						parameters2[k] = parameter
					end
				end
			end
			parameters2.previewFrom = previewFrom
			sendBuildExperienceEvent("CHAT_ATTACHMENT_PREVIEW_OPEN", p, parameters2)
		end,
		logPasteDetected = function(p, characterCount: number, outcome, atMaxAttachments: boolean, surface)
			sendBuildExperienceEvent("CHAT_PASTE_DETECTED", p, {
				surface = surface or "other",
				characterCount = tostring(characterCount),
				outcome = outcome,
				atMaxAttachments = tostring(atMaxAttachments),
			})
		end,
		logCaptureUploaded = function(p, items, capture, assetId: string, p2: number)
			local captureImage = findCaptureImage(items, capture) -- inferred equivalent call
			if captureImage == nil then
				return
			end
			local result = getAttachmentEventParameters.forImage(captureImage)

			local attemptParameters = getAttemptParameters(result)
			setMilliseconds(attemptParameters, "uploadMs", p2) -- inferred equivalent call
			attemptParameters.assetId = assetId
			logLoaded(p, result, attemptParameters)
		end,
		logCaptureUploadFailed = function(p, items, capture, kind, p2: number)
			local captureImage = findCaptureImage(items, capture) -- inferred equivalent call
			if captureImage == nil then
				return
			end
			local result = getAttachmentEventParameters.forImage(captureImage)
			local attemptParameters = getAttemptParameters(result)
			setMilliseconds(attemptParameters, "uploadMs", p2) -- inferred equivalent call

			logLoadFailed(
				p,
				result,
				kind == "Upload timed out" and "UploadTimedOut" or "UploadFailed",
				true,
				attemptParameters
			)
		end,
	}
end

local currentAttachmentTelemetry

local function get()
	local currentAttachmentTelemetry2 = currentAttachmentTelemetry
	if currentAttachmentTelemetry2 ~= nil then
		return currentAttachmentTelemetry2
	end
	local attachmentTelemetry = createAttachmentTelemetry()
	currentAttachmentTelemetry = attachmentTelemetry
	return attachmentTelemetry
end

return {
	create = createAttachmentTelemetry,
	get = get,
}