local CorePackages = game:GetService("CorePackages")
local GuiService = game:GetService("GuiService")
local Package = script.Parent.Parent
local Roact = require(CorePackages.Packages.Roact)
local Cryo = require(CorePackages.Packages.Cryo)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local Foundation = require(CorePackages.Packages.Foundation)
local Skeleton = Foundation.Skeleton

local AssetCard = require(Package.Components.AssetCard)
local InspectAndBuyContext = require(Package.Components.InspectAndBuyContext)
local SetAssetFromBundleInfo = require(Package.Actions.SetAssetFromBundleInfo)

local AssetList = Roact.PureComponent:extend("AssetList")

function AssetList:calculateCanvasSize(maxAssetCardsPerRow, count, assetCardSizeY)
	local current = self.gridFrameRef.current
	local view = self.props.view

	local view2 = self.props.views[view]

	if current then
		local v = view2.TopSizeY + 15
		local yOffset = math.ceil(count / maxAssetCardsPerRow) * (assetCardSizeY + 10) + v
		current.Parent.CanvasSize = UDim2.new(1, 0, 0, yOffset)
	end
end

function AssetList:init()
	local view = self.props.view

	local view2 = self.props.views[view]

	self.gridFrameRef = Roact.createRef()

	self.state = {
		assetCardSizeX = view2.AssetCardMaxSizeX,
		assetCardSizeY = view2.AssetCardMaxSizeY,
		assetCardsLoaded = false,
	}
end

function AssetList:render()
	local view = self.props.view

	local view2 = self.props.views[view]

	local assets = self.props.assets
	local maxAssetCardsPerRow = view2.MaxAssetCardsPerRow
	local assetCardSizeX = self.state.assetCardSizeX
	local assetCardSizeY = self.state.assetCardSizeY
	local children = {}
	local count = 0

	children.UIGridLayout = Roact.createElement("UIGridLayout", {
		CellPadding = UDim2.new(0, 10, 0, 10),
		CellSize = UDim2.new(0, assetCardSizeX, 0, assetCardSizeY),
		SortOrder = Enum.SortOrder.LayoutOrder,
		HorizontalAlignment = Enum.HorizontalAlignment.Left,
		VerticalAlignment = Enum.VerticalAlignment.Top,
		FillDirectionMaxCells = maxAssetCardsPerRow,
	})

	for _, assetInfo in pairs(assets) do
		count += 1
		children[assetInfo.assetId] = Roact.createElement(AssetCard, {
			assetInfo = assetInfo,
			assetCardSizeX = assetCardSizeX,
		})
	end

	if count == 0 then
		for i = 1, 30 do
			children[i] = Roact.createElement(Skeleton, {
				Size = UDim2.new(1, 0, 0, assetCardSizeX),
			})
		end
	else
		self:setState({ assetCardsLoaded = true })
	end

	self:calculateCanvasSize(maxAssetCardsPerRow, count, assetCardSizeY)

	return Roact.createElement("Frame", {
		Size = UDim2.new(1, -(2 * view2.BorderPaddingSize), 1, 0),
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = 3,
		[Roact.Ref] = self.gridFrameRef,
		[Roact.Change.AbsoluteSize] = function(_)
			spawn(function()
				self:resize()
			end)
		end,
	}, children)
end

function AssetList:didMount()
	self:resize()
	self.mounted = true
end

function AssetList:updateAssetsFromBundles()
	local bundles = self.props.bundles
	local assetBundles = self.props.assetBundles
	local assets = self.props.assets
	local list = Cryo.Dictionary.keys(assets)

	if not bundles or Cryo.isEmpty(bundles) then
		return
	end
	local count = 1
	for _, bundle in pairs(bundles) do
		local assetIds = bundle.assetIds
		for i = 1, #assetIds do
			local assetId = tostring(assetIds[i])
			if not table.find(list, assetId) then
				continue
			end

			local assetBundle = assetBundles[assetId] or {}

			if
				#assetBundle == 1
				or count == 1 and #assetBundle > 1 and assets[assetId] and assets[assetId].parentBundleId == nil
			then
				self.props.dispatchSetAssetFromBundleInfo(assetId, bundle)
			end
		end

		count += 1
	end
end

function AssetList:didUpdate(data)
	if self.props.view ~= data.view then
		self:resize()
	end

	if
		self.mounted
		and self.props.gamepadEnabled
		and not self.props.detailsInformation.viewingDetails
		and self.props.visible
		and self.state.assetCardsLoaded
	then
		GuiService.SelectedCoreObject = self.gridFrameRef.current:FindFirstChildWhichIsA("GuiObject")
	end

	if self.props.assetBundles ~= data.assetBundles or self.props.bundles ~= data.bundles then
		self:updateAssetsFromBundles()
	end
end

function AssetList:willUnmount()
	self.mounted = false
end

function AssetList:resize()
	local current = self.gridFrameRef.current
	local view = self.props.view

	local view2 = self.props.views[view]

	if current then
		local maxAssetCardsPerRow = view2.MaxAssetCardsPerRow

		local rounded = math.floor((current.AbsoluteSize.X - 10 * (maxAssetCardsPerRow - 1)) / maxAssetCardsPerRow)
		local assetCardSizeX = math.min(rounded, view2.AssetCardMaxSizeX)
		local assetCardSizeY = math.min(rounded / 0.68, view2.AssetCardMaxSizeY)

		if self.state.assetCardSizeX ~= assetCardSizeX or self.state.assetCardSizeY ~= assetCardSizeY then
			self:setState({
				assetCardSizeX = assetCardSizeX,
				assetCardSizeY = assetCardSizeY,
			})
		end
	end
end

local function AssetListWrapper(props)
	return Roact.createElement(InspectAndBuyContext.Consumer, {
		render = function(views)
			local joined = Cryo.Dictionary.join(props, { views = views })
			return Roact.createElement(AssetList, joined)
		end,
	})
end

return RoactRodux.connect(function(data, _)
	return {
		view = data.view,
		visible = data.visible,
		assets = data.assets,
		bundles = data.bundles,
		assetBundles = data.assetBundles,
		detailsInformation = data.detailsInformation,
		gamepadEnabled = data.gamepadEnabled,
	}
end, function(callback)
	return {
		dispatchSetAssetFromBundleInfo = function(assetId, bundle)
			callback(SetAssetFromBundleInfo(assetId, bundle))
		end,
	}
end)(AssetListWrapper)