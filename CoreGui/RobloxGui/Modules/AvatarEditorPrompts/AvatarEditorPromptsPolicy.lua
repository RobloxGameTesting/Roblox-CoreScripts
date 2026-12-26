local CorePackages = game:GetService("CorePackages")
local PolicyProvider = require(CorePackages.Packages.PolicyProvider)

local memStorageService = PolicyProvider.GetPolicyImplementations.MemStorageService("app-policy")
local AvatarEditorPromptsPolicy = PolicyProvider.withGetPolicyImplementation(memStorageService)

function AvatarEditorPromptsPolicy.Mapper(p)
	return {
		getCustomOutfitNames = function()
			if p.CustomCostumeNames ~= nil then
				return p.CustomCostumeNames
			end
			return true
		end,
	}
end

return AvatarEditorPromptsPolicy