local ProfilePlatform = script:FindFirstAncestor("ProfilePlatform")
local parent = ProfilePlatform.Parent
local React = require(parent.React)

local PriceFooter = require(script.Parent.PriceFooter)

local UserLib = require(parent.UserLib)
local Constants = UserLib.Utils.Constants
local getRbxthumbWithTypeSizeAndOptions = UserLib.Utils.getRbxthumbWithTypeSizeAndOptions

local UIBlox = require(parent.UIBlox)

local Enums = require(ProfilePlatform.Common.Enums)

local FFlagProfilePlatformFixResaleLimitedPrice = require(ProfilePlatform.Flags.FFlagProfilePlatformFixResaleLimitedPrice)

local ItemTile = UIBlox.Tile.ItemTile

local function AssetTile(props)
	local v
	if props.itemType and props.itemType == Enums.ItemTypes.Bundle then
		v = Constants.RbxthumbTypes.BundleThumbnail
	else
		v = Constants.RbxthumbTypes.Asset
	end
	local rbxthumb = getRbxthumbWithTypeSizeAndOptions(props.assetId, v, 150)

	return React.createElement(ItemTile, {
		name = props.name,
		thumbnail = rbxthumb,
		onActivated = props.onActivated,
		useMaxTitleHeight = false,
		titleTextLineCount = 1,
		footer = React.createElement(PriceFooter, {
			price = props.price,
			isOffSale = props.isOffSale,
			lowestResalePrice = if FFlagProfilePlatformFixResaleLimitedPrice then props.lowestResalePrice else nil,
		}),
		Selectable = true,
	})
end

return AssetTile