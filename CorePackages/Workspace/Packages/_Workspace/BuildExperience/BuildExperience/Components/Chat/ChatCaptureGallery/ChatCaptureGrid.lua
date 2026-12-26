local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local CaptureGridItem = require(BuildExperience.Components.MediaSelectionPage.CaptureGridItem)

local Button = Foundation.Button
local Text = Foundation.Text
local View = Foundation.View

local ButtonVariant = Foundation.Enums.ButtonVariant
local FillBehavior = Foundation.Enums.FillBehavior
local InputSize = Foundation.Enums.InputSize

local udim = UDim2.new(0.25, -3, 0, 1)

local function renderTile(layoutOrder: number, content)
	return React.createElement(View, {
		LayoutOrder = layoutOrder,
		Size = udim,
		testId = `ChatCaptureGrid.Tile.{layoutOrder}`,
		aspectRatio = {
			AspectRatio = 1,
			AspectType = Enum.AspectType.ScaleWithParentSize,
			DominantAxis = Enum.DominantAxis.Width,
		},
	}, { Content = content })
end

local function renderEmptyState(text: string) -- 1 equivalent call inferred from this helper
	return React.createElement(Text, {
		LayoutOrder = 1,
		Text = text,
		tag = "size-full-0 auto-y text-body-medium text-align-x-center content-muted",
	})
end

local function ChatCaptureGrid(props)
	local state, setState = React.useState(function()
		return if props.shouldProgressivelyLoad then 0 else #props.captures
	end)
	local ref = React.useRef(state)

	React.useEffect(function()
		if props.isLoading then
			ref.current = 0
			setState(0)
			return
		end
		if not props.shouldProgressivelyLoad then
			ref.current = #props.captures
			setState(#props.captures)
			return
		end

		local flag = false
		task.spawn(function()
			task.wait(0.3)
			for i = ref.current + 1, #props.captures do
				task.wait()
				if flag then
					return
				end
				ref.current = i
				setState(i)
			end
		end)

		return function()
			flag = true
		end
	end, { props.isLoading, props.shouldProgressivelyLoad, #props.captures })

	local tiles = {}
	if props.isLoading then
		for i = 1, 8 do
			tiles[`Placeholder-{i}`] = renderTile(
				i,
				React.createElement(View, {
					tag = "size-full radius-medium bg-shift-200",
					testId = `ChatCaptureGrid.Placeholder.{i}`,
				})
			)
		end
	else
		for i, capture in props.captures do
			tiles[`Capture-{i}`] = renderTile(
				i,
				React.createElement(CaptureGridItem, {
					capture = capture,
					imageContentEnabled = i <= state,
					isSelected = props.isSelected(capture),
					onActivated = props.onCaptureToggled,
					testId = `ChatCaptureGrid.Capture.{i}`,
				})
			)
		end
	end

	return React.createElement(
		View,
		{ tag = "col gap-medium size-full-0 auto-y" },
		{
			EmptyState = if #props.captures == 0 and not props.isLoading then renderEmptyState(props.emptyText) else nil, -- inferred equivalent call
			Grid = if #props.captures > 0 or props.isLoading
				then React.createElement(
					View,
					{ LayoutOrder = 1, tag = "row wrap gap-xsmall size-full-0 auto-y" },
					{
						Captures = React.createElement(React.Fragment, nil, tiles),
					}
				)
				else nil,

			ShowMore = if not props.isFinished and not props.isLoading
				then React.createElement(Button, {
					LayoutOrder = 2,
					fillBehavior = FillBehavior.Fill,
					onActivated = props.onShowMore,
					size = InputSize.Medium,
					text = props.showMoreText,
					variant = ButtonVariant.Standard,
					testId = "ChatCaptureGrid.ShowMore",
				})
				else nil,
		}
	)
end

return React.memo(ChatCaptureGrid)