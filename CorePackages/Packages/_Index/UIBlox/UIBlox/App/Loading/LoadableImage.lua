local RbxAnalyticsService

pcall(function()
	RbxAnalyticsService = game:GetService("RbxAnalyticsService")
end)

local parent = script.Parent
local parent2 = parent.Parent
local parent3 = parent2.Parent
local parent4 = parent3.Parent
local core = parent3.Core

local Roact = require(parent4.Roact)
local t = require(parent4.t)
local Cryo = require(parent4.Cryo)
local Foundation = require(parent4.Foundation)

local Skeleton = Foundation.Skeleton
local DebugProps = require(parent.Enum.DebugProps)
local LoadingStrategy = require(parent.Enum.LoadingStrategy)
local withStyle = require(parent3.Core.Style.withStyle)
local getClosestRadius = require(parent2.Loading.getClosestRadius)

local Images = require(parent3.App.ImageSet.Images)
local ImageSetComponent = require(parent3.Core.ImageSet.ImageSetComponent)
local validateImageSetData = require(core.ImageSet.Validator.validateImageSetData)

local ContentProvider = require(parent3.App.Context.ContentProvider)

local LoadableImage = Roact.PureComponent:extend("LoadableImage")

LoadableImage.validateProps = t.strictInterface({
	AnchorPoint = t.optional(t.Vector2),

	BackgroundColor3 = t.optional(t.Color3),

	BackgroundTransparency = t.optional(t.number),

	cornerRadius = t.optional(t.UDim),

	Image = t.optional(t.union(t.string, validateImageSetData)),

	ImageColor3 = t.optional(t.Color3),

	ImageTransparency = t.optional(t.number),

	ImageRectOffset = t.optional(t.union(t.Vector2, t.table)),

	ImageRectSize = t.optional(t.union(t.Vector2, t.table)),

	LayoutOrder = t.optional(t.integer),

	loadingImage = t.optional(t.union(t.string, t.table)),

	loadingStrategy = t.optional(LoadingStrategy.isEnumValue),

	loadingTimeout = t.optional(t.numberPositive),

	renderOnLoading = t.optional(t.callback),

	renderOnFailed = t.optional(t.callback),

	MaxSize = t.optional(t.Vector2),

	MinSize = t.optional(t.Vector2),

	onLoaded = t.optional(t.callback),

	Position = t.optional(t.UDim2),

	ScaleType = t.optional(t.enum(Enum.ScaleType)),

	Size = t.UDim2,

	TileSize = t.optional(t.UDim2),

	useShimmerAnimationWhileLoading = t.optional(t.boolean),

	showFailedStateWhenLoadingFailed = t.optional(t.boolean),

	ZIndex = t.optional(t.integer),

	shouldHandleReloads = t.optional(t.boolean),

	contentProvider = t.union(t.instanceOf("ContentProvider"), t.table),

	[DebugProps.forceLoading] = t.optional(t.boolean),
	[DebugProps.forceFailed] = t.optional(t.boolean),
})

LoadableImage.defaultProps = {
	BackgroundTransparency = 0,
	cornerRadius = UDim.new(0, 0),
	MaxSize = Vector2.new(math.huge, math.huge),
	MinSize = Vector2.new(0, 0),
	useShimmerAnimationWhileLoading = false,
	showFailedStateWhenLoadingFailed = false,
	loadingStrategy = LoadingStrategy.Default,
	loadingTimeout = 30,
	shouldHandleReloads = false,
}

function LoadableImage:init()
	self.currentImageLoadIndex = 0
	self:setState({ eagerRetrying = false })

	self.imageRef = Roact.createRef()
	self._isMounted = false
end

function LoadableImage:renderShimmer(theme, uiSizeConstraint, tokens)
	return Roact.createElement("Frame", {
		AnchorPoint = self.props.AnchorPoint,
		BorderSizePixel = 0,
		BackgroundColor3 = theme.PlaceHolder.Color,
		BackgroundTransparency = theme.PlaceHolder.Transparency,
		LayoutOrder = self.props.LayoutOrder,
		Position = self.props.Position,
		Size = self.props.Size,
		ZIndex = self.props.ZIndex,
	}, {
		Shimmer = Roact.createElement(Skeleton, {
			Size = UDim2.fromScale(1, 1),
			radius = getClosestRadius({
				None = tokens.Radius.None,
				Small = tokens.Radius.Small,
				Medium = tokens.Radius.Medium,
				Large = tokens.Size.Size_300,
				XLarge = tokens.Radius.Large,
				Circle = tokens.Radius.Circle,
			}, self.props.cornerRadius),
		}),
		UISizeConstraint = uiSizeConstraint,
		UICorner = Roact.createElement("UICorner", { CornerRadius = self.props.cornerRadius }) or nil,
	})
end

function LoadableImage:defaultRenderOnFail(theme, uiSizeConstraint)
	local cornerRadius = self.props.cornerRadius

	local iconsstatusimageunavailable = Images["icons/status/imageunavailable"]
	local vector = iconsstatusimageunavailable.ImageRectSize / Images.ImagesResolutionScale

	return Roact.createElement("Frame", {
		AnchorPoint = self.props.AnchorPoint,
		BorderSizePixel = 0,
		BackgroundColor3 = theme.PlaceHolder.Color,
		BackgroundTransparency = theme.PlaceHolder.Transparency,
		LayoutOrder = self.props.LayoutOrder,
		Position = self.props.Position,
		Size = self.props.Size,
		ZIndex = self.props.ZIndex,
	}, {
		EmptyIcon = Roact.createElement(ImageSetComponent.Label, {
			BackgroundTransparency = 1,
			AnchorPoint = Vector2.new(0.5, 0.5),
			Image = iconsstatusimageunavailable,
			ImageColor3 = theme.UIDefault.Color,
			ImageTransparency = theme.UIDefault.Transparency,
			Position = UDim2.new(0.5, 0, 0.5, 0),
			Size = UDim2.new(0, vector.X, 0, vector.Y),
		}, {
			UICorner = cornerRadius ~= UDim.new(0, 0)
				and Roact.createElement("UICorner", { CornerRadius = cornerRadius })
				or nil,
		}),
		UISizeConstraint = uiSizeConstraint,
		UICorner = cornerRadius ~= UDim.new(0, 0) and Roact.createElement("UICorner", {
			CornerRadius = cornerRadius,
		})
			or nil,
	})
end

function LoadableImage:isImageNonNil(): boolean
	return self.props.Image ~= Roact.None and self.props.Image ~= nil
end

function LoadableImage:getCurrentImageAssetFetchStatus(dict)
	local assetFetchStatusStateKey = self:getAssetFetchStatusStateKey(self.currentImageLoadIndex)
	local currentImageAssetFetchStatus = dict[assetFetchStatusStateKey]
	if currentImageAssetFetchStatus == nil then
		currentImageAssetFetchStatus = Enum.AssetFetchStatus.None
	end

	return currentImageAssetFetchStatus
end

function LoadableImage:isLoadingComplete(p): boolean
	local currentImageAssetFetchStatus = self:getCurrentImageAssetFetchStatus(p)
	if
		currentImageAssetFetchStatus == Enum.AssetFetchStatus.None
		or currentImageAssetFetchStatus == Enum.AssetFetchStatus.Loading
	then
		return false
	end
	if
		(
			currentImageAssetFetchStatus == Enum.AssetFetchStatus.Failure
			or currentImageAssetFetchStatus == Enum.AssetFetchStatus.TimedOut
		)
		and p.eagerRetrying
	then
		return false
	end

	return true
end

function LoadableImage:render()
	local anchorPoint = self.props.AnchorPoint
	local layoutOrder = self.props.LayoutOrder
	local size = self.props.Size
	local position = self.props.Position
	local backgroundColor3 = self.props.BackgroundColor3
	local backgroundTransparency = self.props.BackgroundTransparency
	local cornerRadius = self.props.cornerRadius
	local scaleType = self.props.ScaleType
	local zIndex = self.props.ZIndex
	local image = self.props.Image
	local imageTransparency = self.props.ImageTransparency
	local imageRectOffset = self.props.ImageRectOffset
	local imageRectSize = self.props.ImageRectSize
	local imageColor3 = self.props.ImageColor3
	local maxSize = self.props.MaxSize
	local minSize = self.props.MinSize
	local renderOnLoading = self.props.renderOnLoading
	local renderOnFailed = self.props.renderOnFailed
	local loadingImage = self.props.loadingImage
	local loadingStrategy = self.props.loadingStrategy
	local useShimmerAnimationWhileLoading = self.props.useShimmerAnimationWhileLoading
	local showFailedStateWhenLoadingFailed = self.props.showFailedStateWhenLoadingFailed
	local loadingComplete = self:isImageNonNil() and self:isLoadingComplete(self.state)

	local currentImageAssetFetchStatus = self:getCurrentImageAssetFetchStatus(self.state)
	local flag = currentImageAssetFetchStatus ~= Enum.AssetFetchStatus.None
	local isFailure = currentImageAssetFetchStatus == Enum.AssetFetchStatus.Failure

	local flag2 = false

	if self.props[DebugProps.forceLoading] then
		loadingComplete = false
	end
	if self.props[DebugProps.forceFailed] then
		isFailure = true
	end

	if maxSize.X ~= math.huge or maxSize.Y ~= math.huge or minSize.X ~= 0 or minSize.Y ~= 0 then
		flag2 = true
	end

	local uiSizeConstraint = flag2 and Roact.createElement("UISizeConstraint", {
		MaxSize = maxSize,
		MinSize = minSize,
	})

	return withStyle(function(p)
		local theme = p.Theme
		local tokens = p.Tokens

		if isFailure and renderOnFailed then
			return renderOnFailed()
		elseif isFailure and showFailedStateWhenLoadingFailed then
			return self:defaultRenderOnFail(theme, uiSizeConstraint)
		elseif not loadingComplete and renderOnLoading and loadingStrategy ~= LoadingStrategy.Default then
			return renderOnLoading()
		end
		if not loadingComplete and useShimmerAnimationWhileLoading and loadingStrategy ~= LoadingStrategy.Default then
			return self:renderShimmer(theme, uiSizeConstraint, tokens)
		end

		local v = loadingComplete or loadingStrategy == LoadingStrategy.Default

		local onLoading
		if not loadingComplete and renderOnLoading and loadingStrategy == LoadingStrategy.Default then
			onLoading = renderOnLoading()
		end

		local shimmer

		if
			not loadingComplete
			and useShimmerAnimationWhileLoading
			and loadingStrategy == LoadingStrategy.Default
			and flag
		then
			shimmer = self:renderShimmer(theme, uiSizeConstraint, tokens)
		end

		return Roact.createElement(ImageSetComponent.Label, {
			AnchorPoint = anchorPoint,
			BackgroundColor3 = backgroundColor3 or theme.PlaceHolder.Color,
			BackgroundTransparency = backgroundTransparency or theme.PlaceHolder.Transparency,
			BorderSizePixel = 0,
			Image = v and image or loadingImage,
			ImageTransparency = imageTransparency,
			ImageRectOffset = imageRectOffset,
			ImageRectSize = imageRectSize,
			ImageColor3 = v and imageColor3 or nil,
			LayoutOrder = layoutOrder,
			Position = position,
			ScaleType = scaleType,
			TileSize = self.props.TileSize,
			Size = size,
			ZIndex = zIndex,
			[Roact.Ref] = self.imageRef,
		}, {
			UISizeConstraint = uiSizeConstraint,
			UICorner = cornerRadius ~= UDim.new(0, 0)
				and Roact.createElement("UICorner", { CornerRadius = cornerRadius })
				or nil,
			OnLoading = onLoading,
			Shimmer = shimmer,
		})
	end)
end

function LoadableImage:maybeCallOnLoaded(p)
	if self.props.onLoaded then
		local loadingComplete = self:isLoadingComplete(p)
		local loadingComplete2 = self:isLoadingComplete(self.state)
		if not loadingComplete and loadingComplete2 then
			self.props.onLoaded()
		end
	end
end

function LoadableImage:didUpdate(guiObject, p)
	if guiObject.Image ~= self.props.Image then
		self:loadImage()
	end
	self:maybeCallOnLoaded(p)
end

function LoadableImage:didMount()
	self._isMounted = true

	self:loadImage()
end

function LoadableImage:willUnmount()
	self._isMounted = false
	self:dropConnections()
end

function LoadableImage:isTerminalStatus(assetFetchStatus): boolean
	return assetFetchStatus == Enum.AssetFetchStatus.Success
		or assetFetchStatus == Enum.AssetFetchStatus.Failure
		or assetFetchStatus == Enum.AssetFetchStatus.TimedOut
end

function LoadableImage:getImageUri()
	if self.props.Image then
		if typeof(self.props.Image) == "string" then
			return self.props.Image
		end
		return self.props.Image.Image
	end

	return nil
end

function LoadableImage:awaitImageLoaded(currentImageLoadIndex, assetFetchStatus)
	if self:isTerminalStatus(assetFetchStatus) then
		return
	end

	local imageUri = self:getImageUri()

	local function fn(success) -- 1 equivalent call inferred from this helper
		self:updateAssetFetchStatusForImageLoadIndex(success, currentImageLoadIndex, imageUri)
		self:maybeReportCounter("Await", success)
		if self:isTerminalStatus(success) and self.awaitImageLoadedConnection then
			self.awaitImageLoadedConnection:Disconnect()
			self.awaitImageLoadedConnection = nil
		end
	end

	if imageUri == "" then
		fn(Enum.AssetFetchStatus.Success) -- inferred equivalent call
	else
		local assetFetchStatusChangedSignal = self.props.contentProvider:GetAssetFetchStatusChangedSignal(imageUri)
		self.awaitImageLoadedConnection = assetFetchStatusChangedSignal:Connect(fn)
	end
end

function LoadableImage:maybeReportCounter(p, p2)
	pcall(function()
		local text = "UIBlox_LoadableImage_" .. p .. "_" .. tostring(p2)
		RbxAnalyticsService:ReportCounter(text)
	end)
end

function LoadableImage:preloadImageWithRetryLogic(currentImageLoadIndex)
	local imageUri = self:getImageUri()
	local count = 0

	local assetFetchStatus = Enum.AssetFetchStatus.None
	while true do
		if not self._isMounted then
			return
		end

		if count > 0 then
			task.wait(math.pow(2, count - 1) * 1.5)
		end

		self.props.contentProvider:PreloadAsync({ imageUri }, function(_, p)
			local imageUri2 = self:getImageUri()
			if self._isMounted and imageUri2 == imageUri then
				self:maybeReportCounter("PreloadAsync", p)
				assetFetchStatus = p
				self:updateAssetFetchStatusForImageLoadIndex(p, currentImageLoadIndex, imageUri)
			end
		end)

		local imageUri2 = self:getImageUri()

		if not self._isMounted or imageUri2 ~= imageUri then
			return
		end

		if assetFetchStatus == Enum.AssetFetchStatus.Success then
			break
		end

		count += 1
		if
			assetFetchStatus == Enum.AssetFetchStatus.Failure and count > 3
			or assetFetchStatus == Enum.AssetFetchStatus.TimedOut and count > 5
		then
			break
		end

		self:setState({ eagerRetrying = true })
	end

	self:setState({ eagerRetrying = false })
end

function LoadableImage:getAssetFetchStatusStateKey(p): string
	return "assetFetchStatus_" .. tostring(p)
end

function LoadableImage:updateAssetFetchStatusForImageLoadIndex(p, currentImageLoadIndex, _)
	local assetFetchStatusStateKey = self:getAssetFetchStatusStateKey(currentImageLoadIndex)
	self:setState({ [assetFetchStatusStateKey] = p })
end

function LoadableImage:dropConnections()
	if self.listenForReloadsConnection then
		self.listenForReloadsConnection:Disconnect()
		self.listenForReloadsConnection = nil
	end
	if self.awaitImageLoadedConnection then
		self.awaitImageLoadedConnection:Disconnect()
		self.awaitImageLoadedConnection = nil
	end
end

function LoadableImage:loadImage()
	local currentImageLoadIndex = self.currentImageLoadIndex + 1
	self.currentImageLoadIndex = currentImageLoadIndex

	local imageUri = self:getImageUri()
	local loadingStrategy = self.props.loadingStrategy

	self:dropConnections()

	if imageUri == nil then
		self:updateAssetFetchStatusForImageLoadIndex(
			Enum.AssetFetchStatus.Success,
			currentImageLoadIndex,
			imageUri
		)
		self:setState({ eagerRetrying = false })
		return
	end

	local assetFetchStatus = self.props.contentProvider:GetAssetFetchStatus(imageUri)
	self:maybeReportCounter("InitialStatus", assetFetchStatus)
	self:updateAssetFetchStatusForImageLoadIndex(assetFetchStatus, currentImageLoadIndex, imageUri)

	if self.props.shouldHandleReloads then
		local function fn(p, _)
			self:maybeReportCounter("Reloads", p)
			self:updateAssetFetchStatusForImageLoadIndex(p, currentImageLoadIndex, imageUri)
		end
		local assetFetchStatusChangedSignal = self.props.contentProvider:GetAssetFetchStatusChangedSignal(imageUri)
		self.listenForReloadsConnection = assetFetchStatusChangedSignal:Connect(fn)
	end

	if loadingStrategy == LoadingStrategy.Eager then
		task.spawn(function()
			self:preloadImageWithRetryLogic(currentImageLoadIndex)
		end)
	elseif loadingStrategy == LoadingStrategy.Default then
		self:awaitImageLoaded(currentImageLoadIndex, assetFetchStatus)
	end
end

return function(p)
	return Roact.createElement(ContentProvider.Consumer, {
		render = function(contentProvider)
			local joined = Cryo.Dictionary.join(p, { contentProvider = contentProvider })
			return Roact.createElement(LoadableImage, joined)
		end,
	})
end