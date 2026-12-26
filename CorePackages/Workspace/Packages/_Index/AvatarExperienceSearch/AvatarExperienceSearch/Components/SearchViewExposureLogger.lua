local AvatarExperienceSearch = script:FindFirstAncestor("AvatarExperienceSearch")
local parent = AvatarExperienceSearch.Parent

local React = require(parent.React)
local AppUserLayers = require(parent.ExperimentLayers).AppUserLayers
local IXPServiceWrapper = require(parent.IxpServiceWrapper).IXPServiceWrapper

local FFlagBasedExposureLoggingCatalogPage = require(parent.AvatarExperienceFlags).FFlagBasedExposureLoggingCatalogPage

local function SearchViewExposureLogger()
	React.useEffect(function()
		if FFlagBasedExposureLoggingCatalogPage then
			IXPServiceWrapper:LogFlagLinkedUserLayerExposure(AppUserLayers.AvatarExperienceUASearchView)
		end
	end, {})

	return nil
end

return SearchViewExposureLogger