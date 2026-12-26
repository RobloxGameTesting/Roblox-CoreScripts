local Package = script.Parent.Parent

local CaptureService = game:GetService("CaptureService")

local Types = require(Package.Types)

local FFlagEnableCapturesGalleryRetrievalCoreScript = require(Package.Flags.FFlagEnableCapturesGalleryRetrievalCoreScript)

local FFlagCaptureServiceRetrieveCapturesSafeguard = require(Package.Flags.FFlagCaptureServiceRetrieveCapturesSafeguard)

local function fetchCapturesFromGallery()
	if FFlagEnableCapturesGalleryRetrievalCoreScript then
		local success, result = pcall(function()
			local capturesFromGalleryAsync, v = CaptureService:ReadCapturesFromGalleryAsync()
			if capturesFromGalleryAsync == Enum.ReadCapturesFromGalleryResult.Success then
				return v
			end
			return nil
		end)

		if success and result then
			local result2 = {}
			local currentPage = result:GetCurrentPage()
			for _, v in ipairs(currentPage) do
				table.insert(result2, v)
			end
			return result2
		end

		warn("Failed to retrieve captures from gallery")
		return {}
	end
	if FFlagCaptureServiceRetrieveCapturesSafeguard then
		local success, result = pcall(function()
			return CaptureService:RetrieveCaptures()
		end)
		if success then
			return result
		end

		warn("Failed to retrieve captures from gallery")
		return {}
	end
	return CaptureService:RetrieveCaptures()
end

return fetchCapturesFromGallery