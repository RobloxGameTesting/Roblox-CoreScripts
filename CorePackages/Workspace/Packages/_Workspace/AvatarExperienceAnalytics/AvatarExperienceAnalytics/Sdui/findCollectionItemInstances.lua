local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local CollectionService = game:GetService("CollectionService")
local Impressions = require(parent.Impressions)
local ItemIndex = Impressions.Constants.ItemIndex

local function findCollectionItemInstances(tag: string?)
	local guiObjectsByAttribute = {}
	if not tag then
		return guiObjectsByAttribute
	end
	for _, guiObject in CollectionService:GetTagged(tag) do
		if guiObject:IsA("GuiObject") then
			local attribute = guiObject:GetAttribute(ItemIndex)
			if typeof(attribute) == "number" then
				guiObjectsByAttribute[attribute] = guiObject
			end
		end
	end
	return guiObjectsByAttribute
end

return findCollectionItemInstances