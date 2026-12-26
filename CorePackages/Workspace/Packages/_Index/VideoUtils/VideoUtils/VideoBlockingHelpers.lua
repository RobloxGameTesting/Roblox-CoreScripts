local function isInPipeDenyList(text: string?, text2: string?): boolean
	if not text or not text2 or text2 == "" then
		return false
	end
	for text3 in text2:gmatch("([^|]+)") do
		if typeof(text3) == "string" and string.lower(text3) == string.lower(text) then
			return true
		end
	end
	return false
end

return {
	VideoBlockingTelemetryConfig = {
		eventName = "EdpVideoPreviewBlockingStatus",
		backends = { "Points", "EventIngest" },
		lastUpdated = { 26, 3, 25 },
		description = "Telemetry about whether or not the video is blocked by manufacturer/device/max memory",
		throttlingPercentage = game:DefineFastInt("VideoBlockingTelemetryThrottleHundredthsPercent", 10000),
	},

	isInPipeDenyList = isInPipeDenyList,
}