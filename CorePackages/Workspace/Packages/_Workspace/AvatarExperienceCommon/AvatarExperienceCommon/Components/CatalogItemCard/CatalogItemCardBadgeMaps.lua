local AvatarExperienceCommon = script:FindFirstAncestor("AvatarExperienceCommon")
local parent = AvatarExperienceCommon.Parent
local AvatarExperienceUIKit = require(parent.AvatarExperienceUIKit)
local BuilderIcons = require(parent.BuilderIcons)

local CatalogItemCardItemTypeEnum = require(script.Parent.Enums.CatalogItemCardItemTypeEnum)
local CatalogItemCardItemInfoEnum = require(script.Parent.Enums.CatalogItemCardItemInfoEnum)
local CatalogItemCardStatusIconTypeEnum = require(script.Parent.Enums.CatalogItemCardStatusIconTypeEnum)

local AvatarExperienceFlags = require(parent.AvatarExperienceFlags)
local FFlagAXModeratedItemIconUpdates = AvatarExperienceFlags.FFlagAXModeratedItemIconUpdates
local FFlagAXShowFaeUpsell = AvatarExperienceFlags.FFlagAXShowFaeUpsell

local circleI = if FFlagAXModeratedItemIconUpdates then BuilderIcons.Icon.CircleI else "icons/actions/info_small"

local clockDashed
if FFlagAXModeratedItemIconUpdates then
	clockDashed = BuilderIcons.Icon.ClockDashed
else
	clockDashed = "icons/status/pending_small"
end

local clock = if FFlagAXModeratedItemIconUpdates then BuilderIcons.Icon.Clock else "icons/status/pending_small"
local circleI2 = if FFlagAXModeratedItemIconUpdates then BuilderIcons.Icon.CircleI else "icons/actions/info_small"

local lockClosed
if FFlagAXShowFaeUpsell then
	lockClosed = if FFlagAXModeratedItemIconUpdates then BuilderIcons.Icon.LockClosed else "icons/status/private"
end

local circleI3 = if FFlagAXModeratedItemIconUpdates then BuilderIcons.Icon.CircleI else "icons/status/warning_small"

local triangleExclamation
if FFlagAXModeratedItemIconUpdates then
	triangleExclamation = BuilderIcons.Icon.TriangleExclamation
else
	triangleExclamation = "icons/status/error_large"
end

return {
	itemTypeToContentMap = {
		[CatalogItemCardItemTypeEnum.Limited] = { { type = "icon", icon = "icons/status/item/limited" } },
		[CatalogItemCardItemTypeEnum.Collectible] = {
			{ type = "icon", icon = "icons/status/item/limited" },
			{
				type = "text",
				text = "#",
			},
		},
	},

	itemInfoIconMap = {
		[CatalogItemCardItemInfoEnum.DynamicHead] = "icons/menu/clothing/dynamicHead",
	},

	itemStatusIconTypeToIconMap = {
		[CatalogItemCardStatusIconTypeEnum.Moderated] = circleI,
		[CatalogItemCardStatusIconTypeEnum.PendingModeration] = clockDashed,
		[CatalogItemCardStatusIconTypeEnum.Durable] = clock,
		[CatalogItemCardStatusIconTypeEnum.Info] = circleI2,
		[CatalogItemCardStatusIconTypeEnum.Unavailable] = circleI3,
		[CatalogItemCardStatusIconTypeEnum.Error] = triangleExclamation,
		[CatalogItemCardStatusIconTypeEnum.FAE] = lockClosed,
	},

	rowItemStatusIconTypeToIconMap = {
		[CatalogItemCardStatusIconTypeEnum.Moderated] = circleI,
		[CatalogItemCardStatusIconTypeEnum.PendingModeration] = clockDashed,
		[CatalogItemCardStatusIconTypeEnum.Unavailable] = circleI3,
		[CatalogItemCardStatusIconTypeEnum.Durable] = clock,
	},

	MODERATED_ICON = circleI,
	PENDING_MODERATION_ICON = clockDashed,
	DURABLE_ICON = clock,
	INFO_ICON = circleI2,
	FAE_ICON = lockClosed,
	UNAVAILABLE_ICON = circleI3,
	ERROR_ICON = triangleExclamation,
}