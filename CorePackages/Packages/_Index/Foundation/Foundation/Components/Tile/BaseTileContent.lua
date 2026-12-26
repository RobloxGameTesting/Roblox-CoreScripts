local Foundation = script:FindFirstAncestor("Foundation")
local parent = Foundation.Parent

local React = require(parent.React)

local getTestIdTag = require(Foundation.Utility.getTestIdTag)
local useTokens = require(Foundation.Providers.Style.useTokens)

local udim = UDim2.fromScale(1, 0)

local function slotFrame(layoutOrder: number, children) -- 2 equivalent calls inferred from this helper
	return React.createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = layoutOrder,
		Size = udim,
	}, children)
end

local function BaseTileContent(props)
	local tokens = useTokens()
	local hasContentAction = props.contentAction ~= nil
	local small = tokens.Gap.Small
	local udim_2 = UDim.new(0, if props.isContained then tokens.Padding.Medium else tokens.Padding.Small)
	local udim_3 = if props.isContained then udim_2 else nil
	local size_1200 = tokens.Size.Size_1200

	local title = slotFrame(1, props.title) -- inferred equivalent call
	local metadata = if props.metadata ~= nil then slotFrame(2, props.metadata) else nil -- inferred equivalent call

	local footer
	if props.footer ~= nil then
		footer = React.createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = 3,
			Size = udim,
			[React.Tag] = getTestIdTag(`{props.testId}--footer`),
		}, {
			Padding = React.createElement("UIPadding", { PaddingTop = UDim.new(0, small) }),
			Content = props.footer,
		})
	end

	local children = {
		Padding = React.createElement("UIPadding", {
			PaddingTop = udim_2,
			PaddingBottom = udim_3,
			PaddingLeft = udim_3,
			PaddingRight = udim_3,
		}),
		Layout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
		Footer = footer,
	}

	if hasContentAction then
		children.Header = React.createElement("Frame", {
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = 1,
			Size = udim,
		}, {
			Layout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = UDim.new(0, small),
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Top,
			}),

			Text = React.createElement("Frame", {
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				LayoutOrder = 1,
				Size = UDim2.new(1, -(size_1200 + small), 0, 0),
			}, {
				Layout = React.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.LayoutOrder,
				}),
				Title = title,
				Metadata = metadata,
			}),

			ContentAction = React.createElement("Frame", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				LayoutOrder = 2,
				Size = UDim2.fromOffset(size_1200, tokens.Size.Size_800),
				[React.Tag] = getTestIdTag(`{props.testId}--content-action`),
			}, { Content = props.contentAction }),
		})
	else
		children.Title = title
		children.Metadata = metadata
	end

	return React.createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		LayoutOrder = props.LayoutOrder,
		Size = udim,
		[React.Change.AbsoluteSize] = props.onAbsoluteSizeChanged,
		[React.Tag] = getTestIdTag(`{props.testId}--content`),
	}, children)
end

return React.memo(BaseTileContent)