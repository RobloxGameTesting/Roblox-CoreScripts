local HttpService = game:GetService("HttpService")

local chatTypes = require(script.Parent.chatTypes)

local function createLoading()
	local id = HttpService:GenerateGUID(false)
	return {
		id = id,
		uploadStatus = "uploading",
	}, id
end

local function withPreview(p, previewContent, aspectRatio: number?)
	return {
		id = p.id,
		uploadStatus = "uploading",
		previewContent = previewContent,
		aspectRatio = aspectRatio,
	}
end

local function approve(data, p: string)
	return {
		id = data.id,
		uri = `rbxassetid://{p}`,
		uploadStatus = "uploaded",
		previewContent = data.previewContent,
		aspectRatio = data.aspectRatio,
	}
end

local function fail(data, loadError)
	return {
		id = data.id,
		uploadStatus = "failed",
		previewContent = data.previewContent,
		aspectRatio = data.aspectRatio,
		loadError = loadError,
	}
end

local function canRetry(p)
	local loadError = p.loadError
	return p.uploadStatus == "failed" and loadError ~= nil and chatTypes.isRetryablePickedImageError(loadError)
end

local function retry(data)
	return {
		id = data.id,
		uploadStatus = "uploading",
		previewContent = data.previewContent,
		aspectRatio = data.aspectRatio,
	}
end

return {
	createLoading = createLoading,
	withPreview = withPreview,
	approve = approve,
	fail = fail,
	canRetry = canRetry,
	retry = retry,
}