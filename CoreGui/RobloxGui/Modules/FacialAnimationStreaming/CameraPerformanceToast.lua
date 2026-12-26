local CameraPerformanceToast = {}
CameraPerformanceToast.LOCAL_STORAGE_KEY = "CameraPerformanceUXUnixTimestamp"

function CameraPerformanceToast.new(data)
	local now = data.now or os.time
	local delay = data.delay or task.delay
	local appStorageService = data.AppStorageService

	local function attemptToShow(flag)
		if data.ixpEnabled() then
			local success, result = pcall(function()
				return data.IXPServiceWrapper:GetLayerData(data.ixpLayerName())
			end)

			if not success then
				return
			end

			if not result then
				return
			end
			if not result.UXForCameraPerformanceEnabled then
				return
			end
		end

		local difference = now() - data.sessionStartUnixTime
		if not flag and difference < data.sessionDelaySec then
			delay(data.sessionDelaySec - difference, function()
				attemptToShow(true)
			end)
			return
		end

		local number

		local success, result = pcall(function()
			return appStorageService:GetItem("CameraPerformanceUXUnixTimestamp")
		end)
		if success then
			number = tonumber(result)
		else
			return
		end
		if now() - number < data.deviceDelaySec then
			return
		end

		pcall(function()
			appStorageService:SetItem("CameraPerformanceUXUnixTimestamp", tostring(number))
			appStorageService:Flush()

			data.TrackerMenu:showPrompt(data.TrackerPromptType.LODCameraRecommendDisable)

			data.AnalyticsService:SendEventDeferred("client", "avatarChat", "UXForCameraPerformanceShown", {
				userId = data.getLocalUserId(),
				pid = tostring(data.getPlaceId()),
			})
		end)
	end

	return {
		attemptToShow = function()
			attemptToShow(false)
		end,
	}
end

return CameraPerformanceToast