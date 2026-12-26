local VirtualEvents = script:FindFirstAncestor("VirtualEvents")

local React = require(VirtualEvents.Parent.React)
local Foundation = require(VirtualEvents.Parent.Foundation)
local GetTextSize = require(VirtualEvents.Parent.Style).GetTextSize
local useAnimation = require(VirtualEvents.Hooks.useAnimation)

local Text = Foundation.Text
local useTokens = Foundation.Hooks.useTokens

local function DescriptionExpander(props)
	local tokens = useTokens()
	local bodyLarge = tokens.Typography.BodyLarge

	local state, setState = React.useState(0)
	local function updateDescriptionHeight(x, description) -- 2 equivalent calls inferred from this helper
		local y = GetTextSize(description, bodyLarge.FontSize, bodyLarge.Font, Vector2.new(x, math.huge)).Y
		setState(y)
	end

	local callback = React.useCallback(function(guiObject)
		updateDescriptionHeight(guiObject.AbsoluteSize.X, props.description) -- inferred equivalent call
	end, { props.description })

	React.useEffect(function()
		updateDescriptionHeight(props.width, props.description) -- inferred equivalent call
	end, { props.description, props.width })

	local endOffset = props.isExpanded and math.min(state, props.maxHeight) or math.min(state, 40)
	local startOffset, setStartOffset = React.useState(endOffset)

	useAnimation({
		startOffset = startOffset,
		endOffset = endOffset,
		duration = 0.1,
		easingStyle = "quadratic",
		setAnimationOffset = setStartOffset,
	})

	local element = React.createElement("ScrollingFrame", {
		ZIndex = 2,
		Size = UDim2.new(1, 0, 0, endOffset),
		CanvasSize = UDim2.new(0, 0, 0, state + 2),
		AutomaticCanvasSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		BorderSizePixel = 0,
		ScrollingDirection = Enum.ScrollingDirection.Y,
		ScrollingEnabled = state > props.maxHeight + 10,
		ScrollBarThickness = 0,
	}, {
		Text = React.createElement(Text, {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			Text = props.description,
			TextTruncate = Enum.TextTruncate.None,
			RichText = true,
			textStyle = tokens.Color.Content.Emphasis,
			fontStyle = {
				Font = bodyLarge.Font,
				FontSize = bodyLarge.FontSize,
				LineHeight = 1,
			},
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
		}),
	})

	local element2 = React.createElement("TextButton", {
		ZIndex = 2,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, endOffset),
		Position = UDim2.fromScale(0, 0),
		Text = "",
		Active = state > 50,
		AutoButtonColor = false,
		AutomaticSize = Enum.AutomaticSize.None,
		[React.Event.Activated] = function()
			props.setIsExpanded(true)
		end,
	}, {
		Text = React.createElement(Text, {
			Size = UDim2.new(1, 0, 0, 0),
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundTransparency = 1,
			Text = props.description,
			TextTruncate = Enum.TextTruncate.AtEnd,
			RichText = true,
			textStyle = tokens.Color.Content.Emphasis,
			fontStyle = {
				Font = bodyLarge.Font,
				FontSize = bodyLarge.FontSize,
				LineHeight = 1,
			},
			TextXAlignment = Enum.TextXAlignment.Left,
			TextWrapped = true,
		}),
	})

	return React.createElement("Frame", {
		LayoutOrder = props.layoutOrder,
		BackgroundTransparency = 1,
		Size = UDim2.new(1, 0, 0, startOffset),
		[React.Change.AbsoluteSize] = function(p)
			callback(p)
		end,
	}, {
		Description = if props.isExpanded then element else element2,
	})
end

return DescriptionExpander