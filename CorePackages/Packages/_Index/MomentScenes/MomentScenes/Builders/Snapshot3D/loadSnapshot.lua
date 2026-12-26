local CaptureService = game:GetService("CaptureService")

local function loadSnapshot(p: string)
	local screenshotCaptureObject = CaptureService:GetScreenshotCaptureObject(p)
	if screenshotCaptureObject == nil then
		error("Snapshot3D: args.capturePath is not a screenshot the gallery has listed")
	end
	local snapshotAsync = CaptureService:LoadSnapshotAsync(screenshotCaptureObject)
	if snapshotAsync == nil then
		error("Snapshot3D: the screenshot at args.capturePath has no snapshot")
	end
	return snapshotAsync
end

return loadSnapshot