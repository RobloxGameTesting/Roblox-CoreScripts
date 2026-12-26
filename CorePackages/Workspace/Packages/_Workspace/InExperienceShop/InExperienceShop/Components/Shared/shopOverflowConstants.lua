local InExperienceShop = script:FindFirstAncestor("InExperienceShop")
local parent = InExperienceShop.Parent

local iconName = require(parent.Foundation).Enums.IconName

return {
	OVERFLOW_ICON = iconName.ThreeDotsHorizontal,
	REPORT_ICON = "icons/actions/feedback",
	REPORT_MENU_ITEM_ID = "report",
	CONTENT_PERSONALIZATION_MENU_ITEM_ID = "personalization",
	CONTENT_PERSONALIZATION_ICON = iconName.Gear,
}