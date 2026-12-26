local ContentProvider = game:GetService("ContentProvider")

local function tryLoadRbxthumbAsync(p: string, value: number?): string
	local duration = value or 5

	if ContentProvider:GetAssetFetchStatus(p) == Enum.AssetFetchStatus.Success then
		return p
	end

	ContentProvider:PreloadAsync({ p })

	local elapsed = 0
	while ContentProvider:GetAssetFetchStatus(p) ~= Enum.AssetFetchStatus.Success do
		elapsed += task.wait()

		if elapsed > duration then
			error(`timed out after {duration} seconds when loading {p}`)
		end
	end

	return p
end

return tryLoadRbxthumbAsync