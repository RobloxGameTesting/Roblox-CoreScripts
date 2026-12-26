local CorePackages = game:GetService("CorePackages")
local CoreGui = game:GetService("CoreGui")

local Roact = require(CorePackages.Packages.Roact)
local RoactGamepad = require(CorePackages.Packages.RoactGamepad)
local RoactRodux = require(CorePackages.Packages.RoactRodux)
local t = require(CorePackages.Packages.t)
local UIBlox = require(CorePackages.Packages.UIBlox)
local Foundation = require(CorePackages.Packages.Foundation)
local Skeleton = Foundation.Skeleton

local VerticalScrollViewWithMargin = UIBlox.App.Container.VerticalScrollViewWithMargin
local withStyle = UIBlox.Style.withStyle
local EmptyState = UIBlox.App.Indicator.EmptyState

local ListSection = require(script.ListSection)

local Package = script.Parent.Parent
local GetAssetsDifference = require(Package.GetAssetsDifference)
local AddAnalyticsInfo = require(Package.Actions.AddAnalyticsInfo)

local RobloxGui = CoreGui:WaitForChild("RobloxGui")
local RobloxTranslator = require(CorePackages.Workspace.Packages.RobloxTranslator)

local ItemsList = Roact.PureComponent:extend("ItemsList")

ItemsList.validateProps = t.strictInterface({
	humanoidDescription = t.optional(t.instanceOf("HumanoidDescription")),
	loadingFailed = t.boolean,
	retryLoadDescription = t.callback,
	itemListScrollableUpdated = t.optional(t.callback),

	addAnalyticsInfo = t.callback,
})

function ItemsList:init()
	self:setState({
		canvasSizeY = 0,
		loading = true,
		addedAssetNames = nil,
		removedAssetNames = nil,
	})

	self.mounted = false

	self.frameRef = Roact.createRef()
	self.topGradientVisibleBinding, self.updateTopGradientVisibleBinding = Roact.createBinding(false)
	self.bottomGradientVisibleBinding, self.updateBottomGradientVisibleBinding = Roact.createBinding(false)

	self.addedSectionRef = Roact.createRef()
	self.removedSectionRef = Roact.createRef()
	self.noChangedAssetsRef = Roact.createRef()

	self.lastWasScrollable = nil
	function self.checkIsScrollable()
		local value = self.frameRef:getValue()
		if not value then
			return
		end

		if not self.props.itemListScrollableUpdated then
			return
		end

		local lastWasScrollable = self.state.canvasSizeY > value.AbsoluteSize.Y

		if lastWasScrollable ~= self.lastWasScrollable then
			self.lastWasScrollable = lastWasScrollable
			self.props.itemListScrollableUpdated(lastWasScrollable, value.AbsoluteSize.Y)
		end
	end

	function self.onContentSizeChanged(p)
		self:setState({ canvasSizeY = p.AbsoluteContentSize.Y })
	end

	function self.firstEntryPositionChanged(guiObject)
		local value = self.frameRef:getValue()
		if not value then
			return
		end

		if guiObject.AbsolutePosition.Y < value.AbsolutePosition.Y then
			self.updateTopGradientVisibleBinding(true)
		else
			self.updateTopGradientVisibleBinding(false)
		end
	end

	function self.lastEntryPositionChanged(guiObject)
		local value = self.frameRef:getValue()
		if not value then
			return
		end

		local y = guiObject.AbsolutePosition.Y + guiObject.AbsoluteSize.Y
		local y2 = value.AbsolutePosition.Y + value.AbsoluteSize.Y
		if y > y2 then
			self.updateBottomGradientVisibleBinding(true)
		else
			self.updateBottomGradientVisibleBinding(false)
		end
	end

	function self.loadAssetNames()
		coroutine.wrap(function()
			GetAssetsDifference(self.props.humanoidDescription):andThen(function(data)
				if self.mounted then
					self.props.addAnalyticsInfo(data.addedAssetIds, data.removedAssetIds)

					self:setState({
						loading = false,
						addedAssetNames = data.addedNames,
						removedAssetNames = data.removedNames,
					})
				end
			end, function(_)
				if self.mounted then
					self:setState({ loading = false })
				end
			end)
		end)()
	end

	function self.onRetryLoading()
		self:setState({ loading = true })

		if self.props.humanoidDescription then
			self.loadAssetNames()
		else
			self.props.retryLoadDescription()
		end
	end
end

function ItemsList:createEntriesList()
	local children = {}

	if #self.state.addedAssetNames > 0 then
		local headerText = RobloxTranslator:FormatByKey("CoreScripts.AvatarEditorPrompts.Adding")
		table.insert(
			children,
			Roact.createElement(RoactGamepad.Focusable[ListSection], {
				headerText = headerText,
				items = self.state.addedAssetNames,
				layoutOrder = 1,
				isFirstSection = true,
				isLastSection = #self.state.removedAssetNames == 0,

				NextSelectionDown = self.removedSectionRef,
				[Roact.Ref] = self.addedSectionRef,
			})
		)

		if #self.state.removedAssetNames > 0 then
			table.insert(
				children,
				Roact.createElement("Frame", {
					BackgroundTransparency = 1,
					Size = UDim2.new(1, 0, 0, 20),
					LayoutOrder = 2,
				})
			)
		end
	end

	if #self.state.removedAssetNames > 0 then
		local headerText = RobloxTranslator:FormatByKey("CoreScripts.AvatarEditorPrompts.Removing")
		table.insert(
			children,
			Roact.createElement(RoactGamepad.Focusable[ListSection], {
				headerText = headerText,
				items = self.state.removedAssetNames,
				layoutOrder = 3,
				isFirstSection = #self.state.addedAssetNames == 0,
				isLastSection = true,

				NextSelectionUp = self.addedSectionRef,
				[Roact.Ref] = self.removedSectionRef,
			})
		)
	end

	local flag = #self.state.addedAssetNames == 0 and #self.state.removedAssetNames == 0
	if flag then
		local headerText = RobloxTranslator:FormatByKey("CoreScripts.AvatarEditorPrompts.NoChangedAssets")
		table.insert(
			children,
			Roact.createElement(RoactGamepad.Focusable[ListSection], {
				headerText = headerText,
				items = {},
				layoutOrder = 1,
				isFirstSection = true,
				isLastSection = true,

				[Roact.Ref] = self.noChangedAssetsRef,
			})
		)
	end

	return children
end

function ItemsList:renderItemsList()
	return withStyle(function(p)
		local theme = p.Theme

		local entriesList = self:createEntriesList()
		entriesList.Layout = Roact.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
			Padding = UDim.new(0, 10),
			SortOrder = Enum.SortOrder.LayoutOrder,

			[Roact.Change.AbsoluteContentSize] = self.onContentSizeChanged,
		})

		return Roact.createElement(RoactGamepad.Focusable.Frame, {
			defaultChild = self.addedSectionRef,

			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,

			[Roact.Ref] = self.frameRef,
		}, {
			TopGradient = Roact.createElement("Frame", {
				Visible = self.topGradientVisibleBinding,
				Size = UDim2.new(1, 0, 0, 30),
				Position = UDim2.fromScale(0, 0),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderSizePixel = 0,
				ZIndex = 2,
			}, {
				UIGradient = Roact.createElement("UIGradient", {
					Rotation = 90,

					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, theme.BackgroundUIDefault.Color),
						ColorSequenceKeypoint.new(1, theme.BackgroundUIDefault.Color),
					}),

					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 0),
						NumberSequenceKeypoint.new(1, 1),
					}),
				}),
			}),

			ScrollView = Roact.createElement(VerticalScrollViewWithMargin, {
				size = UDim2.fromScale(1, 1),
				canvasSizeY = UDim.new(0, self.state.canvasSizeY),
			}, entriesList),

			BottomGradient = Roact.createElement("Frame", {
				Visible = self.bottomGradientVisibleBinding,
				Size = UDim2.new(1, 0, 0, 30),
				Position = UDim2.fromScale(0, 1),
				AnchorPoint = Vector2.new(0, 1),
				BackgroundColor3 = Color3.new(1, 1, 1),
				BorderSizePixel = 0,
				ZIndex = 2,
			}, {
				UIGradient = Roact.createElement("UIGradient", {
					Rotation = 90,

					Color = ColorSequence.new({
						ColorSequenceKeypoint.new(0, theme.BackgroundUIDefault.Color),
						ColorSequenceKeypoint.new(1, theme.BackgroundUIDefault.Color),
					}),

					Transparency = NumberSequence.new({
						NumberSequenceKeypoint.new(0, 1),
						NumberSequenceKeypoint.new(1, 0),
					}),
				}),
			}),
		})
	end)
end

function ItemsList:renderLoading()
	return Roact.createElement(Skeleton, {
		Size = UDim2.fromScale(1, 1),
		Position = UDim2.fromScale(0.5, 0.5),
		AnchorPoint = Vector2.new(0.5, 0.5),
	})
end

function ItemsList:renderFailed()
	return Roact.createElement(EmptyState, {
		text = RobloxTranslator:FormatByKey("CoreScripts.AvatarEditorPrompts.ItemsListLoadingFailed"),
		size = UDim2.fromScale(1, 1),
		onActivated = self.onRetryLoading,
	})
end

function ItemsList:render()
	local v = self.state.loading and not self.props.loadingFailed

	if v then
		return self:renderLoading()
	elseif self.state.addedAssetNames then
		return self:renderItemsList()
	end
	return self:renderFailed()
end

function ItemsList:didMount()
	self.mounted = true

	if self.props.humanoidDescription then
		self.loadAssetNames()
	end
	self.checkIsScrollable()
end

function ItemsList:didUpdate(p, _)
	self.checkIsScrollable()

	if p.humanoidDescription ~= self.props.humanoidDescription then
		self:setState({
			loading = true,
			addedAssetNames = Roact.None,
			removedAssetNames = Roact.None,
		})

		self.loadAssetNames()
	end
end

function ItemsList:willUnmount()
	self.mounted = false
end

local function mapDispatchToProps(callback)
	return {
		addAnalyticsInfo = function(addedAssetIds)
			return callback(AddAnalyticsInfo(addedAssetIds))
		end,
	}
end

return RoactRodux.connect(nil, mapDispatchToProps)(ItemsList)