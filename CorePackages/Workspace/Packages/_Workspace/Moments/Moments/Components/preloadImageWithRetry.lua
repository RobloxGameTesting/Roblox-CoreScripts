local ContentProvider = game:GetService("ContentProvider")

local list = { 0.5, 1, 2 }

local function isRetryable(assetFetchStatus): boolean -- 2 equivalent calls inferred from this helper
	return assetFetchStatus == Enum.AssetFetchStatus.Failure or assetFetchStatus == Enum.AssetFetchStatus.TimedOut
end

local function preloadImageWithRetry(p: string, data, data2)
	local contentProvider = if data2 and data2.contentProvider then data2.contentProvider else ContentProvider

	local v = if data2 and data2.retryDelays then data2.retryDelays else list
	local wait = if data2 and data2.wait then data2.wait else task.wait

	for i = 1, #v + 1 do
		local assetFetchStatus
		pcall(function()
			contentProvider:PreloadAsync({ p }, function(p2, p3)
				if p2 == p then
					assetFetchStatus = p3
				end
			end)
		end)

		if not data.isCurrent() then
			return
		end

		local assetFetchStatus2 = contentProvider:GetAssetFetchStatus(p)
		if assetFetchStatus == Enum.AssetFetchStatus.Success or assetFetchStatus2 == Enum.AssetFetchStatus.Success then
			data.onSuccess()
			return
		end

		if not isRetryable(assetFetchStatus) and not isRetryable(assetFetchStatus2) then -- inferred equivalent call
			return
		end

		local entry = v[i]
		if entry == nil then
			break
		end
		wait(entry)
		if not data.isCurrent() then
			return
		end
	end

	data.onGiveUp()
end

return preloadImageWithRetry