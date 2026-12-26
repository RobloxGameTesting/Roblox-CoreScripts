local CoreScriptsPlayerFeedback = script:FindFirstAncestor("CoreScriptsPlayerFeedback")
local parent = CoreScriptsPlayerFeedback.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local Checkbox = Foundation.Checkbox
local ScrollView = Foundation.ScrollView
local Text = Foundation.Text
local View = Foundation.View
local ScrollBarVisibility = Foundation.Enums.ScrollBarVisibility

local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local CaptureTypes = require(CoreScriptsPlayerFeedback.CaptureTypes)
local getCaptureKey = require(CoreScriptsPlayerFeedback.Utils.getCaptureKey)

local memo = React.memo(function(props)
	local capture = props.capture
	local isVideo = capture.CaptureType == Enum.CaptureType.Video
	local isDisabled = props.isDisabled == true

	local onActivated = React.useCallback(function()
		if not isDisabled then
			props.onToggle()
		end
	end, { isDisabled, props.onToggle })

	local callback = React.useCallback(function()
		props.onPreview()
	end, { props.onPreview })

	return React.createElement("ImageButton", {
		BackgroundColor3 = Color3.fromRGB(30, 30, 30),
		BackgroundTransparency = 0,
		BorderSizePixel = 0,
		ClipsDescendants = true,
		Image = "",
		LayoutOrder = props.LayoutOrder,
		Size = UDim2.fromScale(1, 1),
		[React.Event.Activated] = callback,
	}, {
		DisabledOverlay = if isDisabled
			then React.createElement("Frame", {
				BackgroundColor3 = Color3.fromRGB(0, 0, 0),
				BackgroundTransparency = 0.5,
				BorderSizePixel = 0,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 3,
			})
			else nil,

		Preview = if not isVideo
			then React.createElement("ImageLabel", {
				BackgroundTransparency = 1,
				BorderSizePixel = 0,
				ImageContent = Content.fromObject(capture),
				ScaleType = Enum.ScaleType.Crop,
				Size = UDim2.fromScale(1, 1),
				ZIndex = 1,
			})
			else nil,

		CheckboxOverlay = React.createElement("Frame", {
			BackgroundTransparency = 1,
			Size = UDim2.fromScale(1, 1),
			ZIndex = 2,
		}, {
			Checkbox = React.createElement(Checkbox, {
				AnchorPoint = Vector2.new(1, 0),
				isChecked = props.isSelected,
				label = "",
				onActivated = onActivated,
				Position = UDim2.new(1, -4, 0, 4),
			}),
		}),
	})
end)

local memo2 = React.memo(function(props)
	local count = 0
	for _, selectedKey in props.selectedKeys do
		if selectedKey then
			count += 1
		end
	end
	local flag = count >= props.maxSelections

	local localization = useLocalization({
		selectionHint = {
			"CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Captures.Picker.NumSelected",
			count = tostring(count),
			max = tostring(props.maxSelections),
		},
		loading = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Captures.Loading",
		empty = "CoreScripts.FeedbackPrompt.PlayerSupportPrompt.Captures.Empty",
	})

	local children = {
		UIPadding = React.createElement("UIPadding", {
			PaddingTop = UDim.new(0, 2),
			PaddingBottom = UDim.new(0, 2),
			PaddingLeft = UDim.new(0, 2),
			PaddingRight = UDim.new(0, 2),
		}),
		UIGridLayout = React.createElement("UIGridLayout", {
			CellPadding = UDim2.new(0, 4, 0, 4),
			CellSize = UDim2.new(1 / 3, -3, 0, 100),
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
		}),
	}
	for layoutOrder, capture in props.captures do
		local captureKey = getCaptureKey(capture)
		local isSelected = props.selectedKeys[captureKey] == true

		children[captureKey] = React.createElement(memo, {
			capture = capture,
			isSelected = isSelected,
			isDisabled = flag and not isSelected,
			onToggle = function()
				props.onToggle(capture)
			end,
			onPreview = function()
				props.onPreview(capture)
			end,
			LayoutOrder = layoutOrder,
		})
	end

	return React.createElement(View, {
		tag = "col gap-small size-full-0 auto-y",
		Size = UDim2.new(1, 0, 0, 360),
	}, {
		Hint = React.createElement(Text, {
			Text = localization.selectionHint,
			tag = "size-full-0 auto-y text-caption-small text-wrap text-align-x-right content-muted",
			LayoutOrder = 1,
		}),
		Scroll = React.createElement(ScrollView, {
			tag = "fill size-full-0",
			scroll = {
				AutomaticCanvasSize = Enum.AutomaticSize.Y,
				CanvasSize = UDim2.fromScale(1, 0),
				ScrollingDirection = Enum.ScrollingDirection.Y,
				scrollBarVisibility = ScrollBarVisibility.Auto,
			},
			onCanvasPositionChanged = function(scrollingFrame)
				if not props.hasMore or props.isLoading then
					return
				end
				local y = scrollingFrame.AbsoluteCanvasSize.Y
				local y2 = scrollingFrame.AbsoluteWindowSize.Y
				if y <= y2 then
					return
				end
				local y3 = y - y2 - scrollingFrame.CanvasPosition.Y
				if y3 <= 20 then
					props.onLoadMore()
				end
			end,
			LayoutOrder = 2,
		}, {
			Content = React.createElement("Frame", {
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				Size = UDim2.new(1, -12, 0, 0),
			}, {
				Grid = if props.isLoading and #props.captures == 0
					then React.createElement(Text, {
						Text = localization.loading,
						tag = "size-full-0 auto-y text-body-medium text-align-x-center content-muted",
					})
					elseif #props.captures == 0 then React.createElement(Text, {
						Text = localization.empty,
						tag = "size-full-0 auto-y text-body-medium text-align-x-center content-muted",
					})
					else React.createElement("Frame", {
						AutomaticSize = Enum.AutomaticSize.Y,
						BackgroundTransparency = 1,
						Size = UDim2.new(1, 0, 0, 0),
					}, children),
			}),
		}),
	})
end)

return memo2