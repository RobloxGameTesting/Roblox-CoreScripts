local CorePackages = game:GetService("CorePackages")
local ContextActionService = game:GetService("ContextActionService")
local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local Package = script.Parent.Parent
local Colors = require(Package.Colors)
local CreateFavoriteForAsset = require(Package.Thunks.CreateFavoriteForAsset)
local DeleteFavoriteForAsset = require(Package.Thunks.DeleteFavoriteForAsset)
local CreateFavoriteForBundle = require(Package.Thunks.CreateFavoriteForBundle)
local DeleteFavoriteForBundle = require(Package.Thunks.DeleteFavoriteForBundle)
local GetFavoriteForAsset = require(Package.Thunks.GetFavoriteForAsset)
local GetFavoriteForBundle = require(Package.Thunks.GetFavoriteForBundle)
local GotFavoriteForDetailsItem = require(Package.Selectors.GotFavoriteForDetailsItem)
local IsDetailsItemPartOfBundleAndOffsale = require(Package.Selectors.IsDetailsItemPartOfBundleAndOffsale)
local GetIsFavorite = require(Package.Selectors.GetIsFavorite)
local UtilityFunctions = require(Package.UtilityFunctions)
local getSelectionImageObjectRounded = require(Package.getSelectionImageObjectRounded)

local Favorite = require(script.Parent.Common.ControllerShortcutKeycodes).Favorite

local FavoritesButton = Roact.PureComponent:extend("FavoritesButton")

function FavoritesButton:init()
	self.selectedImage = getSelectionImageObjectRounded()
	self.fetchFavoriteRetries = 0

	ContextActionService:BindCoreAction(
		"FavoriteGamepadShortcut",
		function(_, userInputState, _)
			if userInputState == Enum.UserInputState.End then
				self:activateButton()
				return Enum.ContextActionResult.Sink
			end
			return Enum.ContextActionResult.Pass
		end,
		false,
		Favorite
	)
end

function FavoritesButton:willUpdate(p)
	local gotFavoriteForDetailsItem = p.gotFavoriteForDetailsItem
	local getFavoriteForAsset = self.props.getFavoriteForAsset
	local getFavoriteForBundle = self.props.getFavoriteForBundle

	local v = p and p.assetInfo and not gotFavoriteForDetailsItem and self.fetchFavoriteRetries < 10

	if v then
		local assetInfo = p.assetInfo
		local hasParentBundleId = assetInfo and assetInfo.parentBundleId ~= nil

		coroutine.wrap(function()
			if hasParentBundleId then
				local bundleId = UtilityFunctions.getBundleId(assetInfo)
				getFavoriteForBundle(bundleId)
			else
				getFavoriteForAsset(assetInfo.assetId)
			end
		end)()
		self.fetchFavoriteRetries += 1
	end
end

function FavoritesButton:activateButton()
	local isFavorited = self.props.isFavorited
	local isDetailsItemPartOfBundleAndOffsale = self.props.IsDetailsItemPartOfBundleAndOffsale
	local createFavoriteForAsset = self.props.createFavoriteForAsset
	local deleteFavoriteForAsset = self.props.deleteFavoriteForAsset
	local createFavoriteForBundle = self.props.createFavoriteForBundle
	local deleteFavoriteForBundle = self.props.deleteFavoriteForBundle
	local assetInfo = self.props.assetInfo

	if isFavorited then
		if isDetailsItemPartOfBundleAndOffsale then
			local bundleId = UtilityFunctions.getBundleId(assetInfo)
			deleteFavoriteForBundle(bundleId)
		else
			deleteFavoriteForAsset(assetInfo.assetId)
		end
	elseif isDetailsItemPartOfBundleAndOffsale then
		local bundleId = UtilityFunctions.getBundleId(assetInfo)
		createFavoriteForBundle(bundleId)
	else
		createFavoriteForAsset(assetInfo.assetId)
	end
end

function FavoritesButton:willUnmount()
	ContextActionService:UnbindCoreAction("FavoriteGamepadShortcut")
end

function FavoritesButton:render()
	local isFavorited = self.props.isFavorited
	local favoriteButtonRef = self.props.favoriteButtonRef

	return Roact.createElement("ImageButton", {
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundTransparency = 1,
		Size = UDim2.new(0, 44, 0, 44),
		LayoutOrder = 1,
		Image = "rbxasset://textures/ui/InspectMenu/Button_outline.png",
		ImageColor3 = Colors.White,
		ScaleType = Enum.ScaleType.Slice,
		SliceCenter = Rect.new(5, 5, 120, 20),
		SelectionImageObject = self.selectedImage,

		Visible = true,
		[Roact.Ref] = favoriteButtonRef,
		[Roact.Event.Activated] = function()
			self:activateButton()
		end,
	}, {
		FavoriteIcon = Roact.createElement("ImageLabel", {
			AnchorPoint = Vector2.new(0.5, 0.5),
			BackgroundTransparency = 1,
			Size = UDim2.new(0, 26, 0, 26),
			Position = UDim2.new(0, 22, 0, 22),
			Image = isFavorited and "rbxasset://textures/ui/InspectMenu/ico_favorite.png"
				or "rbxasset://textures/ui/InspectMenu/ico_favorite_off.png",
			ImageColor3 = Colors.White,
		}),
	})
end

return RoactRodux.UNSTABLE_connect2(function(data, _)
	local assetId = data.detailsInformation.assetId

	return {
		view = data.view,
		assetInfo = data.assets[assetId],
		bundleInfo = data.bundles,
		gotFavoriteForDetailsItem = GotFavoriteForDetailsItem(data),
		isFavorited = GetIsFavorite(data),
		IsDetailsItemPartOfBundleAndOffsale = IsDetailsItemPartOfBundleAndOffsale(data),
	}
end, function(callback)
	return {
		createFavoriteForAsset = function(p)
			callback(CreateFavoriteForAsset(p))
		end,
		deleteFavoriteForAsset = function(p)
			callback(DeleteFavoriteForAsset(p))
		end,
		createFavoriteForBundle = function(p)
			callback(CreateFavoriteForBundle(p))
		end,
		deleteFavoriteForBundle = function(p)
			callback(DeleteFavoriteForBundle(p))
		end,
		getFavoriteForAsset = function(p)
			callback(GetFavoriteForAsset(p))
		end,
		getFavoriteForBundle = function(p)
			callback(GetFavoriteForBundle(p))
		end,
	}
end)(FavoritesButton)