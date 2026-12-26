local CorePackages = game:GetService("CorePackages")

local Package = script.Parent.Parent
local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local AppFonts = require(CorePackages.Workspace.Packages.Style).AppFonts
local UtilityFunctions = require(Package.UtilityFunctions)
local GetAssetFavoriteCount = require(Package.Thunks.GetAssetFavoriteCount)
local GetBundleFavoriteCount = require(Package.Thunks.GetBundleFavoriteCount)
local GotCurrentFavoriteCount = require(Package.Selectors.GotCurrentFavoriteCount)
local getSelectionImageObjectRegular = require(Package.getSelectionImageObjectRegular)

local Favorites = Roact.PureComponent:extend("Favorites")

function Favorites:setText()
	local assetInfo = self.props.assetInfo or {}
	local hasParentBundleId = assetInfo.parentBundleId ~= nil

	local bundleInfo = self.props.bundleInfo

	if hasParentBundleId then
		local bundleId = UtilityFunctions.getBundleId(assetInfo)
		if bundleInfo[bundleId] then
			self.numFavorites = bundleInfo[bundleId].numFavorites
		end
	elseif assetInfo then
		self.numFavorites = assetInfo.numFavorites
	end
end

function Favorites:init()
	self.numFavorites = ""
	self.selectionImageObject = getSelectionImageObjectRegular()
end

function Favorites:willUpdate(p)
	local getAssetFavoriteCount = self.props.getAssetFavoriteCount
	local getBundleFavoriteCount = self.props.getBundleFavoriteCount

	local assetInfo = p.assetInfo
	if assetInfo then
		local assetInfo2 = p.assetInfo
		local hasParentBundleId = assetInfo2.parentBundleId ~= nil

		local gotCurrentFavoriteCount = p.gotCurrentFavoriteCount

		if not gotCurrentFavoriteCount then
			coroutine.wrap(function()
				if hasParentBundleId then
					local bundleId = UtilityFunctions.getBundleId(assetInfo2)
					getBundleFavoriteCount(bundleId)
				else
					getAssetFavoriteCount(assetInfo2.assetId)
				end
			end)()
		end
	end
end

function Favorites:render()
	self:setText()

	return Roact.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 16),
		BackgroundTransparency = 1,
		LayoutOrder = 3,
	}, {
		FavoriteIcon = Roact.createElement("ImageButton", {
			Selectable = false,
			Size = UDim2.new(0, 16, 0, 16),
			BackgroundTransparency = 1,
			Image = "rbxasset://textures/ui/InspectMenu/ico_favorite.png",
			SelectionImageObject = self.selectionImageObject,
		}),
		FavoriteText = Roact.createElement("TextLabel", {
			Size = UDim2.new(1, -16, 1, 0),
			Position = UDim2.new(0, 21, 0, 0),
			BackgroundTransparency = 1,
			Text = self.numFavorites or "",
			Font = AppFonts.default:getDefault(),
			TextXAlignment = Enum.TextXAlignment.Left,
			TextSize = 12,
			TextColor3 = Color3.new(1, 1, 1),
		}),
	})
end

function Favorites:shouldUpdate(p): boolean
	if not p.detailsInformation.viewingDetails then
		return false
	end

	return true
end

return RoactRodux.UNSTABLE_connect2(function(data, _)
	local assetId = data.detailsInformation.assetId

	return {
		detailsInformation = data.detailsInformation,
		assetInfo = data.assets[assetId],
		bundleInfo = data.bundles,
		gotCurrentFavoriteCount = GotCurrentFavoriteCount(data),
	}
end, function(callback)
	return {
		getAssetFavoriteCount = function(p)
			callback(GetAssetFavoriteCount(p))
		end,
		getBundleFavoriteCount = function(p)
			callback(GetBundleFavoriteCount(p))
		end,
	}
end)(Favorites)