local Package = script.Parent.Parent.Parent

local ParseContentIds = require(Package.util.ParseContentIds)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local Types = require(Package.util.Types)

local getFFlagUGCValidateVersionedContentIds = require(Package.flags.getFFlagUGCValidateVersionedContentIds)

local FetchHSRAssets = {}

function FetchHSRAssets.getData(descendant, p)
	if p.consumerEnv == ValidationEnums.ConsumerEnv.IEC then
		return {}
	end

	local result = {}

	local descendants = descendant:GetDescendants()
	table.insert(descendants, descendant)

	for _, wrapLayer in descendants do
		if not wrapLayer:IsA("WrapLayer") then
			continue
		end

		local hsrAssetId = wrapLayer.HSRAssetId
		if hsrAssetId and hsrAssetId ~= "" then
			local key

			if getFFlagUGCValidateVersionedContentIds() then
				local contentId, v = ParseContentIds.tryParseContentId(hsrAssetId)
				key = if contentId then ParseContentIds.getReferenceKey(contentId, v) else nil
			else
				key = ParseContentIds.tryGetAssetIdFromContentId(hsrAssetId)
			end
			if key and not result[key] then
				local preloadedHsrAsset = p.preloadedHsrAssets[key]
				if preloadedHsrAsset then
					result[key] = preloadedHsrAsset
				else
					local success, result2 = pcall(function()
						return game:GetObjectsAllOrNone(hsrAssetId)
					end)

					if not success then
						return nil
					end

					result[key] = result2 or {}
				end
			end
		end
	end

	return result
end

return FetchHSRAssets