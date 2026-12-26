local AvatarExperienceAnalytics = script:FindFirstAncestor("AvatarExperienceAnalytics")
local parent = AvatarExperienceAnalytics.Parent

local UnifiedEventEnums = require(parent.UnifiedEventEnums)

local UnifiedEventLogConstants = require(AvatarExperienceAnalytics.UnifiedEventLogConstants)

local function getDeferredPurchaseSourceTile(guiObjects, p, p2: string?, p3)
	if p2 == nil then
		return nil
	end

	local attributeName = UnifiedEventLogConstants.ATTRIBUTE_PREFIX .. "itemId"
	local attributeName2 = UnifiedEventLogConstants.ATTRIBUTE_PREFIX .. "itemType"

	local foundGuiObject
	for _, guiObject in guiObjects do
		if guiObject == p then
			continue
		end
		if
			tostring(guiObject:GetAttribute(attributeName)) == tostring(p2)
			and tostring(guiObject:GetAttribute(attributeName2)) == tostring(p3)
		then
			local flag = guiObject:GetAttribute(UnifiedEventLogConstants.SKIP_IMPRESSION_DETECTION) == true
			local v = guiObject:IsA("GuiObject") and guiObject.AbsoluteSize.X > 0 and guiObject.AbsoluteSize.Y > 0

			if flag and v then
				return guiObject
			end

			if foundGuiObject == nil then
				foundGuiObject = guiObject
			end
		end
	end

	return foundGuiObject
end

return getDeferredPurchaseSourceTile