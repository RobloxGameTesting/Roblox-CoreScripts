local CorePackages = game:GetService("CorePackages")
local Package = script.Parent.Parent
local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local Cryo = require(CorePackages.Packages.Cryo)
local UIBlox = require(CorePackages.Packages.UIBlox)
local AppFonts = require(CorePackages.Workspace.Packages.Style).AppFonts
local Images = UIBlox.App.ImageSet.Images
local IconSize = UIBlox.App.Constant.IconSize
local Notification = require(Package.Components.Notification)
local Favorites = require(Package.Components.Favorites)
local UtilityFunctions = require(Package.UtilityFunctions)
local Colors = require(Package.Colors)
local Constants = require(Package.Constants)
local getSelectionImageObjectRegular = require(Package.getSelectionImageObjectRegular)

local InspectAndBuyContext = require(Package.Components.InspectAndBuyContext)

local iconsstatuspremium = Images["icons/status/premium"]

local DetailsText = Roact.PureComponent:extend("DetailsText")

function DetailsText:init()
	self.name = ""
	self.creator = ""
	self.selectedImage = getSelectionImageObjectRegular()
end

function DetailsText:setText()
	local assetInfo = self.props.assetInfo or {}
	local hasParentBundleId = assetInfo.parentBundleId ~= nil

	local bundleInfo = self.props.bundleInfo or {}

	if hasParentBundleId then
		local bundleId = UtilityFunctions.getBundleId(assetInfo)
		if bundleInfo[bundleId] then
			self.name = bundleInfo[bundleId].name or ""
			self.creator = bundleInfo[bundleId].creatorName or ""
		end
	elseif assetInfo then
		self.name = assetInfo.name or ""
		self.creator = assetInfo.creatorName or ""
	end
end

function DetailsText:render()
	self:setText()
	local view = self.props.view
	local showFavoritesCount = self.props.showFavoritesCount
	local assetInfo = self.props.assetInfo or {}
	local hasParentBundleId = assetInfo.parentBundleId ~= nil
	local assetBundle = self.props.assetBundles[assetInfo.assetId]
	local v = hasParentBundleId and #assetBundle > 1

	local hasPremiumPricing = assetInfo.premiumPricing ~= nil
	local xOffset = hasPremiumPricing and IconSize.Regular + 5 or 0

	local isHumanoidRigTypeR6 = Constants.LayeredAssetTypes[assetInfo.assetTypeId] ~= nil
		and self.props.localPlayerModel
		and self.props.localPlayerModel.Humanoid.RigType == Enum.HumanoidRigType.R6
	local limited1Point0 = UtilityFunctions.isLimited1Point0(assetInfo)

	local key
	if v then
		key = Constants.NotificationKeys.MultipleBundleNoticeKey
	elseif hasParentBundleId then
		key = Constants.NotificationKeys.SingleBundleNoticeKey
	elseif limited1Point0 then
		key = Constants.NotificationKeys.LimitedItemNoticeKey
	elseif isHumanoidRigTypeR6 then
		key = Constants.NotificationKeys.LayeredClothingOnR6Key
	end

	return Roact.createElement(InspectAndBuyContext.Consumer, {
		render = function(byView)
			local entry = byView[view]
			return Roact.createElement("Frame", {
				Position = entry.DetailsFramePosition,
				Size = UDim2.new(1, 0, 0, 131),
				BackgroundTransparency = 1,
				LayoutOrder = 1,
			}, {
				Layout = Roact.createElement("UIListLayout", {
					SortOrder = Enum.SortOrder.LayoutOrder,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					VerticalAlignment = Enum.VerticalAlignment.Top,
					FillDirection = Enum.FillDirection.Vertical,
				}),
				Notification = key and Roact.createElement(Notification, { noticeKey = key }),
				AssetName = Roact.createElement("Frame", {
					BackgroundTransparency = 1,
					Size = UDim2.new(1, -10, 0, 50),
					LayoutOrder = 1,
				}, {
					PremiumIcon = hasPremiumPricing and Roact.createElement(
						"ImageLabel",
						Cryo.Dictionary.join(iconsstatuspremium, {
							AnchorPoint = Vector2.new(0, 0.5),
							Position = UDim2.new(0, 0, 0.5, 0),
							BackgroundTransparency = 1,
							Size = UDim2.new(0, IconSize.Regular, 0, IconSize.Regular),
							ImageColor3 = Color3.new(1, 1, 1),
						})
					) or nil,
					PlayerName = Roact.createElement("TextLabel", {
						BackgroundTransparency = 1,
						Position = UDim2.new(0, xOffset, 0, 0),
						Size = UDim2.new(1, xOffset, 0, 50),
						LayoutOrder = 1,
						Text = self.name or "",
						TextXAlignment = Enum.TextXAlignment.Left,
						TextYAlignment = Enum.TextYAlignment.Center,
						TextScaled = true,
						TextSize = 20,
						Font = AppFonts.default:getBold(),
						TextColor3 = Colors.White,
					}, {
						UITextSizeConstraint = Roact.createElement("UITextSizeConstraint", { MaxTextSize = 32 }),
					}),
				}) or Roact.createElement("TextLabel", {
					BackgroundTransparency = 1,
					Size = UDim2.new(1, -10, 0, 50),
					LayoutOrder = 1,
					Text = self.name or "",
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Center,
					TextScaled = true,
					TextSize = 20,
					Font = AppFonts.default:getBold(),
					TextColor3 = Colors.White,
				}, {
					UITextSizeConstraint = Roact.createElement("UITextSizeConstraint", { MaxTextSize = 32 }),
				}),

				FavoriteContainer = showFavoritesCount and Roact.createElement(Favorites),
			})
		end,
	})
end

return RoactRodux.connect(function(data, _)
	local assetId = data.detailsInformation.assetId

	return {
		view = data.view,
		locale = data.locale,
		assetInfo = data.assets[assetId],
		bundleInfo = data.bundles,
		assetBundles = data.assetBundles,
		showFavoritesCount = not data.isSubjectToChinaPolicies,
	}
end)(DetailsText)