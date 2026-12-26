local CoreScriptsPlayerFeedback = script:FindFirstAncestor("CoreScriptsPlayerFeedback")
local parent = CoreScriptsPlayerFeedback.Parent

local React = require(parent.React)

local CaptureTypes = require(CoreScriptsPlayerFeedback.CaptureTypes)
local getCaptureKey = require(CoreScriptsPlayerFeedback.Utils.getCaptureKey)
local uploadCaptureAsset = require(CoreScriptsPlayerFeedback.Utils.uploadCaptureAsset)

local function useCaptureUploads()
	local uploadStatuses, setUploadStatuses = React.useState({})

	local ref = React.useRef({})

	local ref2 = React.useRef({})
	local ref3 = React.useRef(0)

	local anyUploading = React.useMemo(function(): boolean
		for _, uploadStatus in uploadStatuses do
			if uploadStatus.status == "uploading" then
				return true
			end
		end
		return false
	end, { uploadStatuses })

	local hasNonModerationFailure = React.useMemo(function(): boolean
		for _, uploadStatus in uploadStatuses do
			if
				uploadStatus.status == "failed"
				and uploadStatus.failureReason ~= Enum.UploadCaptureResult.CaptureModerated
			then
				return true
			end
		end
		return false
	end, { uploadStatuses })

	local onCapturesAdded = React.useCallback(function(items)
		local capturesByCaptureKey = {}
		for _, capture in items do
			capturesByCaptureKey[getCaptureKey(capture)] = capture
		end

		local captures = {}
		for k, capture in capturesByCaptureKey do
			if uploadStatuses[k] == nil then
				table.insert(captures, capture)
			end
		end

		setUploadStatuses(function(items)
			local result = {}
			for k, item in items do
				if capturesByCaptureKey[k] then
					result[k] = item
				end
			end
			local order = 0
			for _, item in items do
				if item.order and order < item.order then
					order = item.order
				end
			end
			for _, capture in captures do
				order += 1
				local captureKey = getCaptureKey(capture)
				local entry = ref.current[captureKey]
				if entry then
					result[captureKey] = {
						capture = capture,
						status = entry.status,
						assetId = entry.assetId,
						failureReason = entry.failureReason,
						order = order,
					}
				else
					result[captureKey] = { capture = capture, status = "uploading", assetId = nil, order = order }
				end
			end
			return result
		end)

		for _, capture in captures do
			local captureKey = getCaptureKey(capture)
			if ref.current[captureKey] or ref2.current[captureKey] then
				continue
			end
			ref3.current += 1
			local current = ref3.current
			ref2.current[captureKey] = current
			task.spawn(function()
				local assetId, failureReason = uploadCaptureAsset(capture)
				if ref2.current[captureKey] ~= current then
					return
				end
				ref2.current[captureKey] = nil
				local v = {
					capture = capture,
					status = assetId ~= nil and "succeeded" or "failed",
					failureReason = failureReason,
					assetId = assetId,
					order = nil,
				}
				if assetId ~= nil or failureReason == Enum.UploadCaptureResult.CaptureModerated then
					ref.current[captureKey] = v
				end
				setUploadStatuses(function(byCaptureKey)
					if not byCaptureKey[captureKey] then
						return byCaptureKey
					end
					local clone = table.clone(byCaptureKey)
					clone[captureKey] = {
						capture = capture,
						status = v.status,
						failureReason = v.failureReason,
						assetId = v.assetId,
						order = byCaptureKey[captureKey] and byCaptureKey[captureKey].order,
					}
					return clone
				end)
			end)
		end
	end, { uploadStatuses })

	local onCaptureRemoved = React.useCallback(function(key: string)
		setUploadStatuses(function(p)
			local clone = table.clone(p)
			clone[key] = nil
			return clone
		end)
	end, {})

	return {
		uploadStatuses = uploadStatuses,
		anyUploading = anyUploading,
		hasNonModerationFailure = hasNonModerationFailure,
		onCapturesAdded = onCapturesAdded,
		onCaptureRemoved = onCaptureRemoved,
	}
end

return useCaptureUploads