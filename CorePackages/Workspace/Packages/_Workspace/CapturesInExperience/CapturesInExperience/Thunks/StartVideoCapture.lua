local CaptureService = game:GetService("CaptureService")

local enableVideoCaptureApiLua = game:GetEngineFeature("EnableVideoCaptureApiLua")

return function()
	return function(_)
		if enableVideoCaptureApiLua then
			CaptureService:StartVideoCaptureInternalAsync()
		end
	end
end