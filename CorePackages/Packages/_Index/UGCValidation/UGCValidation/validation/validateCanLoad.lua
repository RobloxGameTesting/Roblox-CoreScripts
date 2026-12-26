local UGCValidationService = game:GetService("UGCValidationService")

local Package = script.Parent.Parent

local Analytics = require(Package.Analytics)

local Types = require(Package.util.Types)

local function validateCanLoad(p: string, p2)
	local success, result = pcall(function()
		return UGCValidationService:CanLoadAsset(p)
	end)

	if not success or not result then
		Analytics.reportFailure(Analytics.ErrorType.validateCanLoad, nil, p2)
		return false, { "Asset could not be loaded" }
	end

	return true
end

return validateCanLoad