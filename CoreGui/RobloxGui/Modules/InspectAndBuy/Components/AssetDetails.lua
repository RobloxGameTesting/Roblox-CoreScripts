local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")
local Players = game:GetService("Players")

local Package = script.Parent.Parent
local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local AppFonts = require(CorePackages.Workspace.Packages.Style).AppFonts
local DetailsText = require(Package.Components.DetailsText)
local DetailsThumbnail = require(Package.Components.DetailsThumbnail)
local DetailsDescription = require(Package.Components.DetailsDescription)
local DetailsButtons = require(Package.Components.DetailsButtons)
local TryOnViewport = require(Package.Components.TryOnViewport)
local OpenOverlay = require(Package.Actions.OpenOverlay)
local Overlay = require(Package.Enums.Overlay)
local GetAssetBundles = require(Package.Thunks.GetAssetBundles)
local ReportOpenDetailsPage = require(Package.Thunks.ReportOpenDetailsPage)
local GetEconomyProductInfo = require(Package.Thunks.GetEconomyProductInfo)
local GetCollectibleResellableInstances = require(Package.Thunks.GetCollectibleResellableInstances)
local Colors = require(Package.Colors)
local Constants = require(Package.Constants)
local UtilityFunctions = require(Package.UtilityFunctions)
local tutils = require(CorePackages.Packages.tutils)
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)
local UIBlox = require(CorePackages.Packages.UIBlox)
local Images = UIBlox.App.ImageSet.Images
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local ItemInfoList = require(CorePackages.Workspace.Packages.ItemDetails).ItemInfoList
local AttributionConstants = require(Package.AttributionConstants)

local InspectAndBuyContext = require(Package.Components.InspectAndBuyContext)
local GetFFlagDisplayCollectiblesIcon = require(Package.Flags.GetFFlagDisplayCollectiblesIcon)
local GetItemDetails = require(Package.Thunks.GetItemDetails)
local SetAssetFromBundleInfo = require(Package.Actions.SetAssetFromBundleInfo)

local Modules = CoreGui.RobloxGui.Modules
local Theme = require(Modules.Settings.Theme)

local ControllerBarHeight = require(CoreGui.RobloxGui.Modules.InGameMenuConstants).ControllerBarHeight

local isInExperienceUIVREnabled = require(CorePackages.Workspace.Packages.SharedExperimentDefinition).isInExperienceUIVREnabled

local AssetDetails = Roact.PureComponent:extend("AssetDetails")

function AssetDetails:setScrollingEnabled(scrollingEnabled)
	local stateScrollingEnabled = self.state.scrollingEnabled

	if stateScrollingEnabled ~= scrollingEnabled then
		self:setState({ scrollingEnabled = scrollingEnabled })
	end
end

function AssetDetails:getInfoRowProps()
	local assetInfo = self.props.assetInfo or {}
	local locale = self.props.locale

	local hasParentBundleId = assetInfo.parentBundleId ~= nil

	local v = {
		infoName = RobloxTranslator:FormatByKeyForLocale("Feature.Catalog.Label.Filter.Creator", locale),
		infoData = assetInfo.creatorName or "",
		hasVerifiedBadge = assetInfo.creatorHasVerifiedBadge,
		LayoutOrder = 1,
		Selectable = false,
	}

	local v2

	local creatingUniverseId = assetInfo.creatingUniverseId
	if creatingUniverseId then
		local creatingExperience = self.props.creatingExperiences[creatingUniverseId]

		if creatingExperience then
			local playabilityStatus = creatingExperience.playabilityStatus

			if AttributionConstants.ShowPlayableAttributionMapper[playabilityStatus] then
				local name = creatingExperience.name or ""

				v2 = {
					infoName = RobloxTranslator:FormatByKeyForLocale("Feature.Catalog.Label.Attribution", locale),
					infoData = name,
					onActivate = function()
						self.props.openOverlay(Overlay.AttributionTraversal, creatingExperience)
					end,
					LayoutOrder = 2,
					[Roact.Ref] = self.attributionRef,
					Selectable = true,
				}
			end
		end
	end

	local infoData
	if hasParentBundleId then
		infoData = RobloxTranslator:FormatByKeyForLocale("Feature.Catalog.Label.Bundle", locale)
	else
		local category = Constants.AssetTypeIdToCategory[assetInfo.assetTypeId]
		local entry = Constants.AssetCategoriesLocalized[category]
		local typeLocalized = Constants.AssetTypeIdToTypeLocalized[assetInfo.assetTypeId]

		if entry and typeLocalized then
			local formatted = RobloxTranslator:FormatByKeyForLocale(entry, locale)
			local formatted2 = RobloxTranslator:FormatByKeyForLocale(typeLocalized, locale)

			infoData = formatted .. " | " .. formatted2
		end
	end

	local v3 = {
		infoName = RobloxTranslator:FormatByKeyForLocale("Feature.Catalog.Label.CategoryType", locale),
		infoData = infoData,
		LayoutOrder = 3,
		Selectable = false,
	}

	return {
		v,
		v2,
		v3,
	}
end

function AssetDetails:init()
	self.state = { scrollingEnabled = true }

	self.attributionRef = Roact.createRef()
end

function AssetDetails:willUpdate(p)
	if UtilityFunctions.isCollectibles(self.props.assetInfo) then
		local collectibleItemId = self.props.assetInfo.collectibleItemId
		local resellableInstances = self.props.resellableInstances
		local resellableInstances2 = p.resellableInstances

		local resellableInstance = resellableInstances
			and resellableInstances[collectibleItemId]
			and resellableInstances2
			and resellableInstances2[collectibleItemId]
		if
			resellableInstance
			and tutils.fieldCount(resellableInstances[collectibleItemId]) ~= tutils.fieldCount(resellableInstances2[collectibleItemId])
		then
			self:setState({})
		end
	end

	local parentBundleId = self.props.assetInfo and self.props.assetInfo.parentBundleId
	local bundles = self.props.bundles
	local bundles2 = p.bundles
	if
		parentBundleId
		and bundles
		and bundles[parentBundleId]
		and bundles2
		and bundles2[parentBundleId]
		and bundles2[parentBundleId] ~= bundles[parentBundleId]
	then
		self.props.setAssetFromBundleInfo(self.props.assetInfo.assetId, bundles2[parentBundleId])
	end
end

function AssetDetails:didUpdate(p)
	local reportOpenDetailsPage = self.props.reportOpenDetailsPage
	local assetInfo = self.props.assetInfo
	local assetInfo2 = p.assetInfo

	if assetInfo and assetInfo ~= assetInfo2 then
		local bundles = self.props.bundles
		local hasParentBundleId = assetInfo.parentBundleId ~= nil
		local bundleId = hasParentBundleId and UtilityFunctions.getBundleId(assetInfo)

		if not hasParentBundleId and assetInfo.owned == nil or hasParentBundleId and bundles[bundleId].owned == nil then
			local assetId = assetInfo.assetId
			local avatarItemType = Enum.AvatarItemType.Asset
			if hasParentBundleId then
				assetId = bundleId
				avatarItemType = Enum.AvatarItemType.Bundle
			end
			self.props.getItemDetails(assetId, avatarItemType)
		end
	end

	local v = self.props.detailsInformation.viewingDetails and not p.detailsInformation.viewingDetails

	if v then
		reportOpenDetailsPage(assetInfo)
	end
end

function AssetDetails:render()
	local view = self.props.view
	local detailsInformation = self.props.detailsInformation
	local assetInfo = self.props.assetInfo or {}
	local localPlayerModel = self.props.localPlayerModel
	local scrollingEnabled = self.state.scrollingEnabled
	local locale = self.props.locale
	local iconsstatusitemowned = Images["icons/status/item/owned"]
	local vector = iconsstatusitemowned and iconsstatusitemowned.ImageRectSize / Images.ImagesResolutionScale
		or Vector2.new(0, 0)

	return Roact.createElement(InspectAndBuyContext.Consumer, {
		render = function(byView)
			local entry = byView[view]
			local yOffset = 0

			local quantity = 0

			if GetFFlagDisplayCollectiblesIcon() and UtilityFunctions.isCollectibles(assetInfo) then
				local getCollectibleResellableInstances = self.props.getCollectibleResellableInstances
				local resellableInstances = self.props.resellableInstances
				local userId = Players.LocalPlayer and Players.LocalPlayer.UserId

				getCollectibleResellableInstances(assetInfo.collectibleItemId, userId)

				quantity = resellableInstances
					and resellableInstances[assetInfo.collectibleItemId]
					and tutils.fieldCount(resellableInstances[assetInfo.collectibleItemId])
					or 0
			end

			local limited2Point0_Or_LimitedCollectible = UtilityFunctions.isLimited2Point0_Or_LimitedCollectible(assetInfo)

			if self.props.gamepadEnabled then
				yOffset = -1 * ControllerBarHeight
			end
			yOffset += -Theme.DefaultCornerRadius.Offset

			return Roact.createElement("Frame", {
				Position = UDim2.new(0, entry.BorderPaddingSize, 0, 0),
				Size = UDim2.new(1, -(2 * entry.BorderPaddingSize), 1, yOffset),
				BackgroundTransparency = 0,
				BackgroundColor3 = Colors.Carbon,
				BorderSizePixel = 0,

				Visible = detailsInformation.viewingDetails,
			}, {
				DetailsButtons = Roact.createElement(DetailsButtons, {
					localPlayerModel = localPlayerModel,
				}),
				Container = Roact.createElement("ScrollingFrame", {
					BackgroundTransparency = 1,
					ScrollBarThickness = 0,
					Size = UDim2.new(1, 0, 1, -55),
					ScrollingEnabled = scrollingEnabled,
					Selectable = false,
					CanvasSize = UDim2.new(1, 0, 0, 0),
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
				}, {
					UIListLayout = Roact.createElement("UIListLayout", {
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, 10),
					}),
					DetailsThumbnail = Roact.createElement(DetailsThumbnail),
					TryOnViewport = if isInExperienceUIVREnabled
						then (if detailsInformation.viewingDetails and localPlayerModel then Roact.createElement(TryOnViewport, {
							localPlayerModel = localPlayerModel,
							setScrollingEnabled = function(scrollingEnabled)
								self:setScrollingEnabled(scrollingEnabled)
							end,
						}) else nil)
						else localPlayerModel and Roact.createElement(TryOnViewport, {
							localPlayerModel = localPlayerModel,
							setScrollingEnabled = function(scrollingEnabled)
								self:setScrollingEnabled(scrollingEnabled)
							end,
						}),
					DetailsText = Roact.createElement(DetailsText, {
						localPlayerModel = localPlayerModel,
					}),

					ItemOwnedLabelContainer = limited2Point0_Or_LimitedCollectible and Roact.createElement("Frame", {
						Size = UDim2.new(1, 0, 0, vector.Y + 20),
						BorderSizePixel = 0,
						LayoutOrder = 3,
						BackgroundColor3 = Color3.fromRGB(57, 59, 61),
					}, {
						Corner = Roact.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
						OwnedIcon = Roact.createElement(ImageSetLabel, {
							Size = UDim2.new(0, vector.X, 0, vector.Y),
							Position = UDim2.new(0, 12, 0, 10),
							Image = iconsstatusitemowned,
							BackgroundTransparency = 1,
							BorderSizePixel = 0,
						}),
						ItemOwnedLabel = Roact.createElement("TextLabel", {
							Size = UDim2.new(0, vector.X, 0, vector.Y),
							Position = UDim2.new(0, vector.X + 60, 0, 10),
							Text = RobloxTranslator:FormatByKeyForLocale(
								"InGame.InspectMenu.Label.OwnedItems",
								locale,
								{ QUANTITY = tostring(quantity) }
							),
							Font = AppFonts.default:getDefault(),
							TextSize = 12,
							TextColor3 = Color3.new(1, 1, 1),
							BackgroundTransparency = 1,
						}),
					}),
					DetailsDescription = Roact.createElement(DetailsDescription),
					ItemInfoList = Roact.createElement(ItemInfoList, {
						rowData = self:getInfoRowProps(),
						LayoutOrder = 5,
					}),
				}),
			})
		end,
	})
end

return RoactRodux.UNSTABLE_connect2(function(data, _)
	local assetId = data.detailsInformation.assetId

	return {
		view = data.view,
		detailsInformation = data.detailsInformation,
		assetInfo = data.assets[assetId],
		bundles = data.bundles,
		gamepadEnabled = data.gamepadEnabled,
		locale = data.locale,
		resellableInstances = data.collectibleResellableInstances,
		creatingExperiences = data.creatingExperiences,
	}
end, function(callback)
	return {
		getAssetBundles = function(p)
			callback(GetAssetBundles(p))
		end,
		getEconomyProductInfo = function(player, p, direction)
			callback(GetEconomyProductInfo(player, p, direction))
		end,
		reportOpenDetailsPage = function(p)
			callback(ReportOpenDetailsPage(p))
		end,
		getCollectibleResellableInstances = function(a, b)
			callback(GetCollectibleResellableInstances(a, b))
		end,
		openOverlay = function(attributionTraversal, creatingExperience)
			callback(OpenOverlay(attributionTraversal, creatingExperience))
		end,
		getItemDetails = function(a, b)
			callback(GetItemDetails(a, b))
		end,
		setAssetFromBundleInfo = function(assetId, bundle)
			callback(SetAssetFromBundleInfo(assetId, bundle))
		end,
	}
end)(AssetDetails)