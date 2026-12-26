local CorePackages = game:GetService("CorePackages")
local React = require(CorePackages.Packages.React)
local UIBlox = require(CorePackages.Packages.UIBlox)
local GridMetrics = UIBlox.App.Grid.GridMetrics
local DefaultMetricsGridView = UIBlox.App.Grid.DefaultMetricsGridView
local Constants = require(script.Parent.Parent.Parent.Parent.Constants)

local AvatarItemCard = require(script.Parent.AvatarItemCard)
local ItemTile = UIBlox.Tile.ItemTile

local vector2 = Vector2.new(20, 20)

local function createObjectsFolder(items) -- 5 equivalent calls inferred from this helper
	local r15ArtistIntent = Instance.new("Folder")
	r15ArtistIntent.Name = "R15ArtistIntent"
	for _, item in items do
		item.Parent = r15ArtistIntent
	end
	return { r15ArtistIntent }
end

local function getPart(humanoidModel, childName: string): Instance? -- 15 equivalent calls inferred from this helper
	return (humanoidModel:FindFirstChild(childName))
end

local function getItems(humanoidModel, _: string)
	local asset, asset2, asset3
	for _, accessory in ipairs(humanoidModel:GetChildren()) do
		if accessory:IsA("Accessory") then
			if accessory.AccessoryType == Enum.AccessoryType.Eyebrow then
				asset2 = accessory
			elseif accessory.AccessoryType == Enum.AccessoryType.Eyelash then
				asset = accessory
			elseif accessory.AccessoryType == Enum.AccessoryType.Hair then
				asset3 = accessory
			end
		end
	end

	local items = {
		{
			asset = getPart(humanoidModel, "Head"), -- inferred equivalent call
			partName = "Head",
		},

		{
			asset = createObjectsFolder({ getPart(humanoidModel, "UpperTorso"), getPart(humanoidModel, "LowerTorso") }), -- inferred equivalent call
			partName = "Torso",
		},

		{
			asset = createObjectsFolder({ -- inferred equivalent call
				getPart(humanoidModel, "LeftUpperArm"), -- inferred equivalent call
				getPart(humanoidModel, "LeftLowerArm"), -- inferred equivalent call
				getPart(humanoidModel, "LeftHand"), -- inferred equivalent call
			}),
			partName = "Left Arm",
		},

		{
			asset = createObjectsFolder({ -- inferred equivalent call
				getPart(humanoidModel, "LeftUpperLeg"), -- inferred equivalent call
				getPart(humanoidModel, "LeftLowerLeg"), -- inferred equivalent call
				getPart(humanoidModel, "LeftFoot"), -- inferred equivalent call
			}),
			partName = "Left Leg",
		},

		{
			asset = createObjectsFolder({ -- inferred equivalent call
				getPart(humanoidModel, "RightUpperArm"), -- inferred equivalent call
				getPart(humanoidModel, "RightLowerArm"), -- inferred equivalent call
				getPart(humanoidModel, "RightHand"), -- inferred equivalent call
			}),
			partName = "Right Arm",
		},

		{
			asset = createObjectsFolder({ -- inferred equivalent call
				getPart(humanoidModel, "RightUpperLeg"), -- inferred equivalent call
				getPart(humanoidModel, "RightLowerLeg"), -- inferred equivalent call
				getPart(humanoidModel, "RightFoot"), -- inferred equivalent call
			}),
			partName = "Right Leg",
		},
	}

	if asset2 then
		table.insert(items, {
			asset = asset2,
			partName = "Eyebrows",
		})
	end

	if asset then
		table.insert(items, {
			asset = asset,
			partName = "Eyelashes",
		})
	end

	if asset3 then
		table.insert(items, {
			asset = asset3,
			partName = "Hair",
		})
	end

	return items
end

local function AvatarPartGrid(props)
	local items, setItems = React.useState({})
	React.useEffect(function()
		if props.humanoidModel then
			local humanoidModelClone = props.humanoidModel:Clone()
			setItems(getItems(humanoidModelClone, props.name))
		else
			local list = ({})
			for i = 1, 6 do
				list[i] = {}
			end
			setItems(list)
		end
	end, { props.humanoidModel })

	React.useEffect(function()
		if items[1] and items[1].asset then
			local dict = {}

			for k, item in items do
				dict[k] = {
					asset = item.asset,
					partName = item.partName,
				}
			end
			setItems(dict)
		end
	end, { props.name })

	local v = if props.screenSize.Y > props.screenSize.X
		then Constants.ItemCardWidthPortrait
		else Constants.ItemCardWidthLandscape

	local renderItem = React.useCallback(function(p)
		if p.asset then
			return React.createElement(AvatarItemCard, {
				asset = p.asset,
				bodyName = props.name,
				partName = p.partName,
				viewportSize = v,
			})
		end

		return React.createElement(ItemTile)
	end, { v, props.name })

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
				minimumItemWidth = v,
			}),
			renderItem = renderItem,
			itemPadding = vector2,
			items = items,
		}),
	})
end

return AvatarPartGrid