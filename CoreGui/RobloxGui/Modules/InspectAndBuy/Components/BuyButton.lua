local CorePackages = game:GetService("CorePackages")
local TextService = game:GetService("TextService")
local GuiService = game:GetService("GuiService")
local MarketplaceService = game:GetService("MarketplaceService")
local Roact = require(CorePackages.Packages.Roact)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local AppFonts = require(CorePackages.Workspace.Packages.Style).AppFonts
local Package = script.Parent.Parent
local Colors = require(Package.Colors)
local PromptPurchase = require(Package.Thunks.PromptPurchase)
local getSelectionImageObjectRounded = require(Package.getSelectionImageObjectRounded)

local UtilityFunctions = require(Package.UtilityFunctions)

local BuyButton = Roact.PureComponent:extend("BuyButton")

function BuyButton:init()
	self.selectedImage = getSelectionImageObjectRounded()
	self.connections = {}
	self.lastGamepadFocus = nil

	function self.onPromptPurchaseFinished()
		if self.props.gamepadEnabled and self.props.visible then
			GuiService.SelectedCoreObject = self.lastGamepadFocus
		end
	end
end

function BuyButton:render()
	local itemType = self.props.itemType
	local itemId = self.props.itemId
	local showRobuxIcon = self.props.showRobuxIcon
	local forSale = self.props.forSale
	local promptPurchase = self.props.promptPurchase
	local buyText = self.props.buyText
	local buyButtonRef = self.props.buyButtonRef
	local collectibleItemId = self.props.collectibleItemId
	local collectibleLowestAvailableResaleProductId = self.props.collectibleLowestAvailableResaleProductId
	local collectibleLowestAvailableResaleItemInstanceId = self.props.collectibleLowestAvailableResaleItemInstanceId
	local collectibleLowestResalePrice = self.props.collectibleLowestResalePrice

	local limited2Point0_Or_LimitedCollectible = UtilityFunctions.isLimited2Point0_Or_LimitedCollectible(self.props.assetInfo)
	local udim = UDim2.new(0, self:getBuyButtonTextSize(buyText), 1, 0)

	local v = 0

	if not forSale then
		v = 0.5
	end

	return Roact.createElement("ImageButton", {
		AnchorPoint = Vector2.new(0.5, 0),
		BackgroundTransparency = 1,
		Size = UDim2.new(0.5, -32, 0, 44),
		Image = "rbxasset://textures/ui/InspectMenu/Button_white.png",
		ImageColor3 = Colors.Green,
		SelectionImageObject = self.selectedImage,
		LayoutOrder = 3,
		ImageTransparency = v,
		[Roact.Ref] = buyButtonRef,
		[Roact.Event.Activated] = function()
			if forSale then
				if self.props.gamepadEnabled and self.props.visible then
					self.lastGamepadFocus = GuiService.SelectedCoreObject
					GuiService.SelectedCoreObject = nil
				end
				promptPurchase(
					itemId,
					itemType,
					collectibleItemId,
					collectibleLowestAvailableResaleProductId,
					collectibleLowestAvailableResaleItemInstanceId,
					collectibleLowestResalePrice,
					limited2Point0_Or_LimitedCollectible
				)
			end
		end,
	}, {
		UIListLayout = Roact.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
		}),
		RobuxIcon = Roact.createElement("ImageLabel", {
			BackgroundTransparency = 1,
			Size = UDim2.new(0, 16, 0, 16),
			Image = "rbxasset://textures/ui/common/robux_small.png",
			ImageTransparency = v,
			ImageColor3 = Colors.White,
			LayoutOrder = 1,
			Visible = showRobuxIcon,
		}),
		BuyText = Roact.createElement("TextLabel", {
			BackgroundTransparency = 1,
			Size = udim,
			Text = tostring(buyText),
			Font = AppFonts.default:getDefault(),
			TextSize = 16,
			TextColor3 = Colors.White,
			TextTransparency = v,
			LayoutOrder = 2,
			TextXAlignment = Enum.TextXAlignment.Center,
		}),
	})
end

function BuyButton:didMount()
	local promptPurchaseFinishedConnection = MarketplaceService.PromptPurchaseFinished:Connect(self.onPromptPurchaseFinished)

	local promptBundlePurchaseFinishedConnection = MarketplaceService.PromptBundlePurchaseFinished:Connect(self.onPromptPurchaseFinished)
	table.insert(self.connections, promptPurchaseFinishedConnection)
	table.insert(self.connections, promptBundlePurchaseFinishedConnection)
end

function BuyButton:willUnmount()
	for _, connection in pairs(self.connections) do
		connection:Disconnect()
	end
end

function BuyButton:getBuyButtonTextSize(buyText)
	if self.props.buyButtonRef.current then
		local textSize = TextService:GetTextSize(
			tostring(buyText),
			16,
			AppFonts.default:getDefault(),
			Vector2.new(self.props.buyButtonRef.current.AbsoluteSize.X, 5000)
		)
		self.props.buyButtonRef.Size = UDim2.new(0, 1, 0, textSize.Y)
		return textSize.X > 32 and textSize.X or 32
	end

	return 0
end

return RoactRodux.UNSTABLE_connect2(function(data, _)
	local assetId = data.detailsInformation.assetId

	return {
		locale = data.locale,
		view = data.view,
		assetInfo = data.assets[assetId],
		gamepadEnabled = data.gamepadEnabled,
		visible = data.visible,
	}
end, function(callback)
	return {
		promptPurchase = function(player, p, p2, p3, p4, p5, p6)
			callback(
				PromptPurchase(
					player,
					p,
					p2,
					p3,
					p4,
					p5,
					p6
				)
			)
		end,
	}
end)(BuyButton)