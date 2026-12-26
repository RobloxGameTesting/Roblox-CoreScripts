local Package = script.Parent.Parent.Parent
local Constants = require(Package.Constants)
local Types = require(Package.util.Types)
local ValidationEnums = require(Package.validationSystem.ValidationEnums)
local CollectionService = game:GetService("CollectionService")
local ErrorSourceStrings = require(Package.validationSystem.ErrorSourceStrings)

local getFFlagUGCValidateNoExtraTagsRequireHsrAssets = require(Package.flags.getFFlagUGCValidateNoExtraTagsRequireHsrAssets)

local NoExtraTags = {}

NoExtraTags.categories = Constants.AllAssetUploadCategories
if getFFlagUGCValidateNoExtraTagsRequireHsrAssets() then
	NoExtraTags.requiredData = {
		ValidationEnums.SharedDataMember.rootInstance,
		ValidationEnums.SharedDataMember.hsrAssets,
	}
else
	NoExtraTags.requiredData = { ValidationEnums.SharedDataMember.rootInstance }
end
NoExtraTags.expectedFailures = { "Asset_EF_TaggedJacket", "Bundle_EF_BodyWithLLLTagged.LeftLeg" }

local function collectTaggedPaths(descendant, list)
	local descendants = descendant:GetDescendants()
	table.insert(descendants, descendant)
	for _, descendant2 in descendants do
		if #CollectionService:GetTags(descendant2) > 0 then
			table.insert(list, descendant2:GetFullName())
		end
	end
end

function NoExtraTags.run(call, p)
	local list = {}
	collectTaggedPaths(p.rootInstance, list)

	if getFFlagUGCValidateNoExtraTagsRequireHsrAssets() then
		for _, hsrAsset in p.hsrAssets do
			for _, instance in hsrAsset do
				collectTaggedPaths(instance, list)
			end
		end
	else
		local hsrAssets = p.hsrAssets
		if type(hsrAssets) == "table" then
			for _, hsrAsset in hsrAssets do
				if type(hsrAsset) == "table" then
					for _, instance in hsrAsset do
						collectTaggedPaths(instance, list)
					end
				end
			end
		end
	end

	if #list > 0 then
		call:fail(ErrorSourceStrings.Keys.InstanceTagsFound, {
			ProblematicDescendantPaths = table.concat(list, ", "),
		})
	end
end

return NoExtraTags