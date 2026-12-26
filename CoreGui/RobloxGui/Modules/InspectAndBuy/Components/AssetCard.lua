local CorePackages = game:GetService("CorePackages")
local Package = script.Parent.Parent
local UIBlox = require(CorePackages.Packages.UIBlox)
local Images = UIBlox.App.ImageSet.Images
local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local AppFonts = require(CorePackages.Workspace.Packages.Style).AppFonts
local Colors = require(Package.Colors)
local Constants = require(Package.Constants)
local SetDetailsInformation = require(Package.Actions.SetDetailsInformation)
local getSelectionImageObjectRegular = require(Package.getSelectionImageObjectRegular)
local InspectAndBuyContext = require(Package.Components.InspectAndBuyContext)
local LimitedLabel = require(Package.Components.LimitedLabel)
local UtilityFunctions = require(Package.UtilityFunctions)

local GetFFlagDisplayCollectiblesIcon = require(Package.Flags.GetFFlagDisplayCollectiblesIcon)

local GetFFlagIBEnableCollectiblesSystemSupport = require(Package.Flags.GetFFlagIBEnableCollectiblesSystemSupport)

local AssetCard = Roact.Component:extend("AssetCard")

function AssetCard:init()
	self.selectedImage = getSelectionImageObjectRegular()
end

function AssetCard:render()
	local view = self.props.view
	local equipped = self.props.equipped
	local assetInfo = self.props.assetInfo
	local openDetails = self.props.openDetails
	local assetCardSizeX = self.props.assetCardSizeX
	local iconsstatusitemlimited = Images["icons/status/item/limited"]
	local vector = iconsstatusitemlimited and iconsstatusitemlimited.ImageRectSize / Images.ImagesResolutionScale
		or Vector2.new(0, 0)

	return Roact.createElement(InspectAndBuyContext.Consumer, {
		render = function(byView)
			local entry = byView[view]
			local collectibles = GetFFlagDisplayCollectiblesIcon() and UtilityFunctions.isCollectibles(assetInfo)

			local limitedQuantity
			local limited1Point0_LimitedUnique
			local udim
			if GetFFlagIBEnableCollectiblesSystemSupport() then
				limitedQuantity = UtilityFunctions.hasLimitedQuantity(assetInfo)
				limited1Point0_LimitedUnique = UtilityFunctions.isLimited1Point0_LimitedUnique(assetInfo)
					or UtilityFunctions.isLimited2Point0_Or_LimitedCollectible(assetInfo)

				local v
				if limited1Point0_LimitedUnique then
					v = Constants.LimitedIconFrameSizeXOffset * 2
				else
					v = Constants.LimitedIconFrameSizeXOffset
				end

				udim = UDim2.new(0, vector.X + v, 0, vector.Y + Constants.LimitedIconFrameSizeYOffset)
			end

			return Roact.createElement("ImageButton", {
				BackgroundTransparency = 0,
				BorderSizePixel = 0,
				BackgroundColor3 = Colors.Gray2,
				Selectable = true,
				SelectionImageObject = self.selectedImage,
				[Roact.Event.Activated] = function()
					openDetails(assetInfo.assetId)
				end,
			}, {
				AssetThumbnail = Roact.createElement("ImageButton", {
					Size = UDim2.new(1, 0, 0, assetCardSizeX),
					BackgroundTransparency = 0,
					BorderSizePixel = 0,
					BackgroundColor3 = Colors.Graphite,
					Selectable = false,
					AutoButtonColor = false,
					Image = "rbxthumb://type=Asset&id=" .. assetInfo.assetId .. "&w=150&h=150",
					[Roact.Event.Activated] = function()
						openDetails(assetInfo.assetId)
					end,
				}),
				AssetNameBackground = Roact.createElement("Frame", {
					Size = UDim2.new(1, 0, 1, -assetCardSizeX),
					Position = UDim2.new(0, 0, 0, assetCardSizeX),
					BorderSizePixel = 0,
					BackgroundColor3 = Color3.fromRGB(44, 45, 47),
				}, {
					AssetName = Roact.createElement("TextLabel", {
						BackgroundTransparency = 1,
						Size = UDim2.new(1, -10, 1, -10),
						TextTruncate = Enum.TextTruncate.AtEnd,
						Position = UDim2.new(0, 5, 0, 5),
						TextWrapped = true,
						Text = assetInfo.name or "",
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Center,
						TextSize = 12,
						TextScaled = true,
						Font = AppFonts.default:getDefault(),
						TextColor3 = Color3.new(1, 1, 1),
					}, {
						UITextSizeConstraint = Roact.createElement("UITextSizeConstraint", {
							MaxTextSize = entry.AssetTextMaxSize,
						}),
					}),
				}),
				EquippedFrame = Roact.createElement("ImageLabel", {
					Size = UDim2.new(1, 0, 1, 0),
					BackgroundTransparency = 1,
					ZIndex = 2,
					Visible = equipped,
					Image = "rbxasset://textures/ui/InspectMenu/gr-item-selector.png",
					ImageColor3 = Colors.Green,
					ScaleType = Enum.ScaleType.Slice,
					SliceCenter = Rect.new(2.5, 2.5, 2.5, 2.5),
				}),
				Corner = Roact.createElement("ImageLabel", {
					Position = UDim2.new(1, -25, 0, 0),
					Size = UDim2.new(0, 25, 0, 25),
					BackgroundTransparency = 1,
					ZIndex = 2,
					Visible = equipped,
					Image = "rbxasset://textures/ui/InspectMenu/gr-item-selector-triangle.png",
					ImageColor3 = Colors.Green,
				}),

				LimitedLabel = (if GetFFlagIBEnableCollectiblesSystemSupport() then limitedQuantity else collectibles)
					and Roact.createElement(LimitedLabel, {
						frameSize = if GetFFlagIBEnableCollectiblesSystemSupport()
							then udim
							else UDim2.new(0, vector.X + 18, 0, vector.Y + 4),
						framePosition = UDim2.new(0, 16, 0, assetCardSizeX - vector.Y - 20),
						imageSize = UDim2.new(0, vector.X, 0, vector.Y),
						imagePosition = UDim2.new(0, 5, 0, 2),
						textSize = UDim2.new(0, vector.X, 0, vector.Y),
						textPosition = UDim2.new(0, 5 + vector.X, 0, 2),
						text = if GetFFlagIBEnableCollectiblesSystemSupport() and not limited1Point0_LimitedUnique
							then nil
							else "#",
					}),
			})
		end,
	})
end

return RoactRodux.UNSTABLE_connect2(function(data, p)
	local assetId = p.assetInfo.assetId

	return {
		view = data.view,
		equipped = data.equippedAssets[assetId] == true,
		locale = data.locale,
	}
end, function(callback)
	return {
		openDetails = function(p)
			callback(SetDetailsInformation(true, p))
		end,
	}
end)(AssetCard)