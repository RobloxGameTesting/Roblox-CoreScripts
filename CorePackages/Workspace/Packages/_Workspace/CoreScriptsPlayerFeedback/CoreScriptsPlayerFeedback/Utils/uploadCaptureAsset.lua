local enableCaptureUploadForSupportTicket = game:GetEngineFeature("EnableCaptureUploadForSupportTicket")

local enableCheckUploadCaptureStatusForSupportTicket = game:GetEngineFeature("EnableCheckUploadCaptureStatusForSupportTicket")

local function uploadCaptureAsset(p, options)
	if not enableCaptureUploadForSupportTicket or not enableCheckUploadCaptureStatusForSupportTicket then
		return nil, Enum.UploadCaptureResult.UploadFailed
	end

	local v = options or game:GetService("CaptureService")

	local success, result, v2 = pcall(function()
		return v:StartUploadCaptureForSupportTicketAsync(p)
	end)
	if not success or result ~= Enum.UploadCaptureResult.Success then
		local v3
		if success and result ~= nil then
			v3 = result
		else
			v3 = Enum.UploadCaptureResult.UploadFailed
		end
		return nil, v3
	end

	for _ = 1, 120 do
		task.wait(5)

		local success2, result2, v3 = pcall(function()
			return v:CheckUploadCaptureStatusForSupportTicketAsync(v2)
		end)
		if not success2 then
			return nil, Enum.UploadCaptureResult.UploadFailed
		end
		if result2 == Enum.UploadCaptureResult.Success then
			return v3, nil
		elseif result2 ~= Enum.UploadCaptureResult.UploadPending then
			return nil, result2
		end
	end

	return nil, Enum.UploadCaptureResult.UploadFailed
end

return uploadCaptureAsset