local MomentsCommon = script:FindFirstAncestor("MomentsCommon")

local preloadConstants = require(MomentsCommon.Media.Preload.preloadConstants)

game:DefineFastInt("MomentsPreloadDownloadWindowForward", preloadConstants.downloadWindow.forward)
game:DefineFastInt("MomentsPreloadDownloadWindowBack", preloadConstants.downloadWindow.back)
game:DefineFastInt("MomentsPreloadDecodeWindowForward", preloadConstants.decodeWindow.forward)
game:DefineFastInt("MomentsPreloadDecodeWindowBack", preloadConstants.decodeWindow.back)
game:DefineFastInt("MomentsPreloadDecodeRetryDelayMs", 2000)
game:DefineFastInt("MomentsPreloadMaxDecodeRetries", 2)
game:DefineFastInt("MomentsScreenshotDurationSeconds", preloadConstants.screenshotDurationSeconds)

local function getDownloadWindow()
	return {
		forward = game:GetFastInt("MomentsPreloadDownloadWindowForward"),
		back = game:GetFastInt("MomentsPreloadDownloadWindowBack"),
	}
end

local function getDecodeWindow()
	return {
		forward = game:GetFastInt("MomentsPreloadDecodeWindowForward"),
		back = game:GetFastInt("MomentsPreloadDecodeWindowBack"),
	}
end

local function getDecodeRetryDelayMs()
	return game:GetFastInt("MomentsPreloadDecodeRetryDelayMs")
end

local function getMaxDecodeRetries()
	return game:GetFastInt("MomentsPreloadMaxDecodeRetries")
end

local function getScreenshotDurationSeconds()
	return game:GetFastInt("MomentsScreenshotDurationSeconds")
end

return {
	getDownloadWindow = getDownloadWindow,
	getDecodeWindow = getDecodeWindow,
	getDecodeRetryDelayMs = getDecodeRetryDelayMs,
	getMaxDecodeRetries = getMaxDecodeRetries,
	getScreenshotDurationSeconds = getScreenshotDurationSeconds,
}