local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent

local ContentPosition = require(script.Parent.ContentPosition)
local validateDetailsPageComponentList = require(script.Parent.validateDetailsPageComponentList)

local getPlatformConfig = require(script.Parent.getPlatformConfig)
local DetailsPageTitleContent = require(script.Parent.DetailsPageTitleContent)

local Roact = require(parent.Roact)
local t = require(parent.t)

local DetailsPageBody = Roact.PureComponent:extend("DetailsPageBody")

DetailsPageBody.validateProps = t.strictInterface({
	titleText = t.optional(t.string),
	subTitleText = t.optional(t.string),
	renderInfoContent = t.optional(t.callback),

	componentList = t.optional(validateDetailsPageComponentList),
	dualPanelBreakpoint = t.optional(t.number),
	sideMargin = t.optional(t.number),
	bodyClipsDescendants = t.optional(t.boolean),
	maxContentWidth = t.optional(t.number),

	showPageDetails = t.optional(t.boolean),

	deviceType = t.optional(t.string),
	bottomPadding = t.optional(t.number),
})

DetailsPageBody.defaultProps = {
	bodyClipsDescendants = true,
	showPageDetails = false,
}

function DetailsPageBody:init()
	self.state = { containerWidth = nil }
	self.containerFrameRef = Roact.createRef()

	self.mounted = false

	function self.onContainerSizeChange(guiObject)
		if not self.mounted then
			return
		end

		self:setState(function(p, _)
			if p.containerWidth ~= guiObject.AbsoluteSize.x then
				return { containerWidth = guiObject.AbsoluteSize.x }
			end
			return nil
		end)
	end
end

function DetailsPageBody:renderSinglePanel()
	local children = {
		Layout = Roact.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Vertical,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 24),
		}),
		UISizeConstraint = if self.props.maxContentWidth
			then Roact.createElement("UISizeConstraint", {
				MaxSize = Vector2.new(self.props.maxContentWidth, math.huge),
			})
			else nil,
	}

	for k, component in pairs(self.props.componentList) do
		children[k .. "Container"] = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = component.portraitLayoutOrder,
			ZIndex = component.portraitZIndex,
		}, { [k] = component.renderComponent() })
	end

	return {
		Panel = Roact.createElement("Frame", {
			AnchorPoint = Vector2.new(0.5, 0),
			Position = UDim2.fromScale(0.5, 0),
			Size = UDim2.fromScale(1, 0),
			ClipsDescendants = false,
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
		}, children),
	}
end

function DetailsPageBody:renderDualPanel()
	local offset = if self.state.containerWidth < 1920 then 48 else 96

	local children = {
		Layout = Roact.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Vertical,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 24),
		}),
	}

	local children2 = {
		Layout = Roact.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Vertical,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, 24),
		}),
	}

	for k, component in pairs(self.props.componentList) do
		local currentChildren = children
		if component.landscapePosition == ContentPosition.Right then
			currentChildren = children2
		end
		currentChildren[k .. "Container"] = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			LayoutOrder = component.landscapeLayoutOrder,
		}, { [k] = component.renderComponent() })
	end

	local leftPanel = Roact.createElement("Frame", {
		Size = UDim2.new(0.5, -offset / 2, 0, 0),
		ClipsDescendants = true,
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 1,
	}, children)

	local rightPanel = Roact.createElement("Frame", {
		Size = UDim2.new(0.5, -offset / 2, 0, 0),
		ClipsDescendants = false,
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = 2,
	}, children2)

	return {
		Layout = Roact.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Horizontal,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			HorizontalAlignment = Enum.HorizontalAlignment.Center,
			Padding = UDim.new(0, offset),
		}),
		LeftPanel = leftPanel,
		RightPanel = rightPanel,
	}
end

function DetailsPageBody:renderBodyContent()
	local dualPanelBreakpoint = self.props.dualPanelBreakpoint or 1280

	if self.state.containerWidth and self.props.componentList then
		if dualPanelBreakpoint > self.state.containerWidth then
			return self:renderSinglePanel()
		end
		return self:renderDualPanel()
	end

	return {}
end

function DetailsPageBody:render()
	local platformConfig = getPlatformConfig(self.props.deviceType)

	local sideMargin = if self.props.sideMargin then self.props.sideMargin else platformConfig.sideMargin

	return Roact.createElement("Frame", {
		Size = UDim2.fromScale(1, 0),
		BackgroundTransparency = 1,
		ClipsDescendants = self.props.bodyClipsDescendants,
		AutomaticSize = Enum.AutomaticSize.Y,
		[Roact.Ref] = self.containerFrameRef,
		[Roact.Change.AbsoluteSize] = self.onContainerSizeChange,
	}, {
		Layout = Roact.createElement("UIListLayout", {
			SortOrder = Enum.SortOrder.LayoutOrder,
			FillDirection = Enum.FillDirection.Vertical,
			VerticalAlignment = Enum.VerticalAlignment.Top,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
		}),
		UIPadding = Roact.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, sideMargin),
			PaddingRight = UDim.new(0, sideMargin),
		}),
		TitleInfo = self.props.showPageDetails and Roact.createElement(DetailsPageTitleContent, {
			titleText = self.props.titleText,
			subTitleText = self.props.subTitleText,
			renderInfoContent = self.props.renderInfoContent,
			verticalAlignment = Enum.VerticalAlignment.Top,
			layoutOrder = 1,
		} or nil),

		Padding = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, if not self.props.showPageDetails then 24 else sideMargin),
			BackgroundTransparency = 1,
			LayoutOrder = 2,
		}),
		ContentFrame = Roact.createElement("Frame", {
			Size = UDim2.fromScale(1, 0),
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.Y,
			LayoutOrder = 3,
		}, self:renderBodyContent()),
		BottomPadding = Roact.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, self.props.bottomPadding or 3 * sideMargin),
			BackgroundTransparency = 1,
			LayoutOrder = 4,
		}),
	})
end

function DetailsPageBody:didMount()
	self.mounted = true

	if self.containerFrameRef.current then
		self.onContainerSizeChange(self.containerFrameRef.current)
	end
end

function DetailsPageBody:willUnmount()
	self.mounted = false
end

return DetailsPageBody