local chatTypes = require(script.Parent.chatTypes)

local byUploadStatus = {
	uploading = "Loading",
	uploaded = "Ready",
	failed = "Error",
}

local function getImageAttachmentStatus(p)
	return p.uploadStatus == nil and "Ready" or byUploadStatus[p.uploadStatus]
end

return getImageAttachmentStatus