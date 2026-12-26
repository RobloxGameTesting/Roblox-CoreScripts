local CorePackages = game:GetService("CorePackages")
local UIBlox = require(CorePackages.Packages.UIBlox)
local Images = UIBlox.App.ImageSet.Images
local Package = script.Parent.Parent
local LimitedLabel = require(Package.Components.LimitedLabel)
local Constants = require(Package.Constants)
local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local UtilityFunctions = require(Package.UtilityFunctions)
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)

local InspectAndBuyContext = require(Package.Components.InspectAndBuyContext)

local GetFFlagDisplayCollectiblesIcon = require(Package.Flags.GetFFlagDisplayCollectiblesIcon)

local GetFFlagIBEnableCollectiblesSystemSupport = require(Package.Flags.GetFFlagIBEnableCollectiblesSystemSupport)
local defineFastFlag = game:DefineFastFlag("FixBundleThumbnailOnDetailPage", false)

local DetailsThumbnail = Roact.PureComponent:extend("DetailsThumbnail")

local function isPartOfBundleAndOffsale(assetInfo) -- 1 equivalent call inferred from this helper
	return assetInfo and assetInfo.parentBundleId ~= nil or false
end

function DetailsThumbnail:getUrl()
	local assetInfo = self.props.assetInfo
	local detailsInformation = self.props.detailsInformation
	local bundles = self.props.bundles
	local bundleId = UtilityFunctions.getBundleId(assetInfo)

	if isPartOfBundleAndOffsale(assetInfo) and bundles[bundleId] and bundles[bundleId].costumeId then -- inferred equivalent call
		return if defineFastFlag
			then "rbxthumb://type=BundleThumbnail&id=" .. tostring(bundleId) .. "&w=420&h=420"
			else "rbxthumb://type=Outfit&id=" .. bundles[bundleId].costumeId .. "&w=420&h=420"
	end
	return "rbxthumb://type=Asset&id=" .. detailsInformation.assetId .. "&w=420&h=420"
end

function DetailsThumbnail:render()
	local view = self.props.view
	local detailsInformation = self.props.detailsInformation
	local tryingOnInfo = self.props.tryingOnInfo
	local locale = self.props.locale
	local assetInfo = self.props.assetInfo
	local iconsstatusitemlimited = Images["icons/status/item/limited"]
	local vector = iconsstatusitemlimited and iconsstatusitemlimited.ImageRectSize / Images.ImagesResolutionScale
		or Vector2.new(0, 0)

	return Roact.createElement(InspectAndBuyContext.Consumer, {
		render = function(byView)
			local entry = byView[view]
			local collectibles = GetFFlagDisplayCollectiblesIcon() and UtilityFunctions.isCollectibles(assetInfo)

			local limitedQuantity

			local udim
			local text

			if GetFFlagIBEnableCollectiblesSystemSupport() and assetInfo then
				limitedQuantity = UtilityFunctions.hasLimitedQuantity(assetInfo)
				local limited1Point0_LimitedUnique = UtilityFunctions.isLimited1Point0_LimitedUnique(assetInfo)
					or UtilityFunctions.isLimited2Point0_Or_LimitedCollectible(assetInfo)

				local v
				if limited1Point0_LimitedUnique then
					v = Constants.LimitedIconFrameSizeXOffset * 2
				else
					v = Constants.LimitedIconFrameSizeXOffset
				end

				udim = UDim2.new(0, vector.X + v, 0, vector.Y + Constants.LimitedIconFrameSizeYOffset)

				if limited1Point0_LimitedUnique then
					text = "#"
						.. "    "
						.. RobloxTranslator:FormatByKeyForLocale("InGame.InspectMenu.Label.LimitedItems", locale)
				else
					text = "    "
						.. RobloxTranslator:FormatByKeyForLocale("InGame.InspectMenu.Label.LimitedItems", locale)
				end
			end

			return Roact.createElement("Frame", {
				Position = entry.DetailsThumbnailFramePosition,
				Size = UDim2.new(
					1,
					0,
					0,
					GetFFlagDisplayCollectiblesIcon() and Constants.DetailsThumbnailFrameHeight or 300
				),
				BackgroundTransparency = 1,
				LayoutOrder = 2,
				Visible = not tryingOnInfo.tryingOn,
			}, {
				Thumbnail = detailsInformation.viewingDetails and Roact.createElement("ImageLabel", {
					Position = entry.DetailsThumbnailPosition,
					AnchorPoint = entry.DetailsThumbnailAnchorPoint,
					Size = UDim2.new(1, 0, 1, 0),
					BackgroundTransparency = 1,
					Image = self:getUrl(),
				}, {
					AspectRatioConstraint = Roact.createElement("UIAspectRatioConstraint", {
						AspectRatio = 1,
						AspectType = Enum.AspectType.FitWithinMaxSize,
						DominantAxis = entry.DetailsThumbnailARDominantAxis,
					}),
				}),

				LimitedLabel = (if GetFFlagIBEnableCollectiblesSystemSupport() then limitedQuantity else collectibles)
					and Roact.createElement(LimitedLabel, {
						frameSize = if GetFFlagIBEnableCollectiblesSystemSupport()
							then udim
							else UDim2.new(0, vector.X + 18, 0, vector.Y + 6),
						framePosition = UDim2.new(0, 0, 0, Constants.DetailsThumbnailFrameHeight - vector.Y - 8),
						imageSize = UDim2.new(0, vector.X, 0, vector.Y),
						imagePosition = UDim2.new(0, 4, 0, 3),
						textSize = UDim2.new(0, 4 + vector.X, 0, vector.Y),
						textPosition = UDim2.new(0, 5 + vector.X, 0, 3),
						text = if GetFFlagIBEnableCollectiblesSystemSupport()
							then text
							else "#" .. "    " .. RobloxTranslator:FormatByKeyForLocale(
								"InGame.InspectMenu.Label.LimitedItems",
								locale
							),
					}),
			})
		end,
	})
end

return RoactRodux.UNSTABLE_connect2(function(data, _)
	local assetId = data.detailsInformation.assetId

	return {
		view = data.view,
		tryingOnInfo = data.tryingOnInfo,
		detailsInformation = data.detailsInformation,
		assetInfo = data.assets[assetId],
		locale = data.locale,
		bundles = data.bundles,
	}
end)(DetailsThumbnail)