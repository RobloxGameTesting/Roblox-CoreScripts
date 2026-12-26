local Package = script.Parent.Parent

local CaptureService = game:GetService("CaptureService")

local CapturesRetrieved = require(Package.Actions.CapturesRetrieved)
local Constants = require(Package.Constants)
local Types = require(Package.Types)
local fetchCapturesFromGallery = require(Package.Utils.fetchCapturesFromGallery)

local FFlagEnableCapturesGalleryRetrievalCoreScript = require(Package.Flags.FFlagEnableCapturesGalleryRetrievalCoreScript)

local FFlagCaptureServiceRetrieveCapturesSafeguard = require(Package.Flags.FFlagCaptureServiceRetrieveCapturesSafeguard)
local FFlagCapturesFetchUseSharedUtility = require(Package.Flags.FFlagCapturesFetchUseSharedUtility)

local function getSelectedCapture(state) -- 1 equivalent call inferred from this helper
	local selectedCaptureIndex = state[Constants.RoduxKey].Carousel.SelectedCaptureIndex
	if selectedCaptureIndex ~= nil then
		return state[Constants.RoduxKey].Captures[selectedCaptureIndex]
	end

	return nil
end

return function()
	return function(object)
		local selectedCapture = getSelectedCapture(object:getState()) -- inferred equivalent call

		if FFlagCapturesFetchUseSharedUtility then
			local capturesFromGallery = fetchCapturesFromGallery()
			object:dispatch(CapturesRetrieved(capturesFromGallery, selectedCapture))
		elseif FFlagEnableCapturesGalleryRetrievalCoreScript then
			local success, result = pcall(function()
				local capturesFromGalleryAsync, v = CaptureService:ReadCapturesFromGalleryAsync()
				if capturesFromGalleryAsync == Enum.ReadCapturesFromGalleryResult.Success then
					return v
				end
				return nil
			end)

			local list = {}
			if success then
				local currentPage = result:GetCurrentPage()
				for _, v in ipairs(currentPage) do
					table.insert(list, v)
				end
				object:dispatch(CapturesRetrieved(list, selectedCapture))
			else
				warn("Failed to retrieve captures from gallery")
			end
		elseif FFlagCaptureServiceRetrieveCapturesSafeguard then
			local success, result = pcall(function()
				return CaptureService:RetrieveCaptures()
			end)
			if success then
				object:dispatch(CapturesRetrieved(result, selectedCapture))
			else
				warn("Failed to retrieve captures from gallery")
			end
		else
			local captures = CaptureService:RetrieveCaptures()
			object:dispatch(CapturesRetrieved(captures, selectedCapture))
		end
	end
end