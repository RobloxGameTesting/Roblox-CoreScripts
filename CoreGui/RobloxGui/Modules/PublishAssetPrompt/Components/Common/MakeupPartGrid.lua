local CorePackages = game:GetService("CorePackages")
local React = require(CorePackages.Packages.React)
local UIBlox = require(CorePackages.Packages.UIBlox)
local GridMetrics = UIBlox.App.Grid.GridMetrics
local DefaultMetricsGridView = UIBlox.App.Grid.DefaultMetricsGridView
local ItemTile = UIBlox.Tile.ItemTile

local Constants = require(script.Parent.Parent.Parent.Constants)
local AvatarItemCard = require(script.Parent.Parent.PublishAvatarPrompt.AvatarParts.AvatarItemCard)

local vector2 = Vector2.new(20, 20)

local dict = {
	[Enum.AvatarAssetType.FaceMakeup] = "Face Makeup",
	[Enum.AvatarAssetType.LipMakeup] = "Lip Makeup",
	[Enum.AvatarAssetType.EyeMakeup] = "Eye Makeup",
	[Enum.AvatarAssetType.EyebrowAccessory] = "Eyebrow",
	[Enum.AvatarAssetType.EyelashAccessory] = "Eyelash",
}

local function getItemsFromFolder(makeupFolder, name: string, makeupEntries, flag: boolean)
	local items = {}
	local children = makeupFolder:GetChildren()

	for i, asset in ipairs(children) do
		if asset:IsA("Decal") or asset:IsA("Accessory") then
			local partName = name
			local assetType

			if makeupEntries and makeupEntries[i] then
				assetType = makeupEntries[i].assetType
			end

			if flag then
				local name2 = asset.Name
				if assetType and dict[assetType] then
					name2 = dict[assetType]
				end
				partName = name .. " - " .. name2
			end

			local layoutOrder = i
			if makeupEntries and makeupEntries[i] and makeupEntries[i].sortOrder then
				layoutOrder = makeupEntries[i].sortOrder
			end

			table.insert(items, {
				asset = asset,
				assetType = assetType,
				bodyName = nil,
				partName = partName,
				LayoutOrder = layoutOrder,
			})
		end
	end

	table.sort(items, function(a, b)
		return (a.LayoutOrder or 0) < (b.LayoutOrder or 0)
	end)

	return items
end

local function MakeupPartGrid(props)
	local items, setItems = React.useState({})

	local v = props.showAssetTypeInLabel == nil or props.showAssetTypeInLabel

	React.useEffect(function()
		if props.makeupFolder then
			setItems(getItemsFromFolder(props.makeupFolder, props.name, props.makeupEntries, v))
		elseif props.singleDecal then
			local name
			local partName = props.name
			local singleAssetType = props.singleAssetType

			if v then
				name = props.name
				partName = props.singleDecal.Name
				if singleAssetType and dict[singleAssetType] then
					partName = dict[singleAssetType]
				end
			end

			setItems({
				{
					asset = props.singleDecal,
					assetType = singleAssetType,
					bodyName = name,
					partName = partName,
					LayoutOrder = 1,
				},
			})
		else
			local list = ({})
			for i = 1, 2 do
				list[i] = {}
			end
			setItems(list)
		end
	end, { props.makeupFolder, props.singleDecal })

	React.useEffect(function()
		if items[1] and items[1].asset then
			local dict2 = {}
			for k, item in items do
				local _bodyName = item.bodyName
				local _partName = item.partName
				local partName

				if v then
					local v2 = item.assetType and dict[item.assetType] or ""
					partName = props.name .. " - " .. v2
				else
					partName = props.name
				end

				dict2[k] = {
					asset = item.asset,
					assetType = item.assetType,
					bodyName = nil,
					partName = partName,
					LayoutOrder = item.LayoutOrder,
				}
			end
			setItems(dict2)
		end
	end, { props.name })

	local v2 = if props.screenSize.Y > props.screenSize.X
		then Constants.ItemCardWidthPortrait
		else Constants.ItemCardWidthLandscape

	local renderItem = React.useCallback(function(props)
		if props.asset then
			return React.createElement(AvatarItemCard, {
				asset = props.asset,
				assetType = props.assetType,
				bodyName = props.bodyName,
				partName = props.partName,
				viewportSize = v2,
			})
		end
		return React.createElement(ItemTile)
	end, { v2, props.name })

	return React.createElement("Frame", {
		Size = UDim2.fromScale(1, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = props.LayoutOrder,
		BackgroundTransparency = 1,
	}, {
		Grid = React.createElement(DefaultMetricsGridView, {
			getItemHeight = function(x: number): number
				return x * (4 / 3)
			end,
			getItemMetrics = GridMetrics.makeCustomMetricsGetter({
				minimumItemsPerRow = 2,
				minimumItemWidth = v2,
			}),
			renderItem = renderItem,
			itemPadding = vector2,
			items = items,
		}),
	})
end

return MakeupPartGrid