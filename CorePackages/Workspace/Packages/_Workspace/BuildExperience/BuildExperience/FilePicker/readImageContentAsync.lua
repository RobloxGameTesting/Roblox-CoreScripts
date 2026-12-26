local AssetService = game:GetService("AssetService")

local function readImageContentAsync(p)
	local success, result = pcall(function()
		return AssetService:ReadImageContentAsync(p)
	end)
	return if success then result else nil
end

return readImageContentAsync