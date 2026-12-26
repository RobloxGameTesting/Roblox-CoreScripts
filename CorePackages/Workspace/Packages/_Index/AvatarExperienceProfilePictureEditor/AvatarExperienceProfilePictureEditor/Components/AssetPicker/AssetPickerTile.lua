local AvatarExperienceProfilePictureEditor = script:FindFirstAncestor("AvatarExperienceProfilePictureEditor")
local parent = AvatarExperienceProfilePictureEditor.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local AvatarExperienceCommon = require(parent.AvatarExperienceCommon)
local AvatarExperienceUIKit = require(parent.AvatarExperienceUIKit)

local View = Foundation.View
local Icon = Foundation.Icon
local IconSize = Foundation.Enums.IconSize
local CatalogItemCard = AvatarExperienceCommon.Components.CatalogItemCard.CatalogItemCard
local ItemCardThumbnail = AvatarExperienceUIKit.ItemCardComponents.ItemCardThumbnail

local function buildPresentationSlot(name, url: string?)
	local content
	local alignxcenteralignycentersizefullpaddingsmall = false

	if name then
		alignxcenteralignycentersizefullpaddingsmall = true
		content = React.createElement(Icon, {
			name = name,
			size = IconSize.Large,
		})
	elseif url then
		content = React.createElement(ItemCardThumbnail, { url = url })
	end

	if content == nil then
		return nil
	end

	return React.createElement(View, {
		tag = {
			["align-x-center align-y-center size-full padding-small"] = alignxcenteralignycentersizefullpaddingsmall,
			["size-full padding-small"] = not alignxcenteralignycentersizefullpaddingsmall,
		},
	}, { Content = content })
end

local function AssetPickerTile(props)
	local item = props.item
	local isSelected = item.id == props.selectedId
	local onDetailsActivated = props.onDetailsActivated
	local v = isSelected and onDetailsActivated ~= nil

	return React.createElement(CatalogItemCard, {
		title = item.label,
		presentationSlot = buildPresentationSlot(item.iconName, item.image),
		priceLineContent = item.priceLineContent,
		isSelected = isSelected,
		onActivated = function()
			props.onSelect(item.id)
		end,
		onOverlayButtonActivated = if v and onDetailsActivated
			then function()
				onDetailsActivated(item.id)
			end
			else nil,

		overlayButtonText = if v then props.labels.details else nil,
		headerAspectRatio = 1,
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = props.layoutOrder,
	})
end

return AssetPickerTile