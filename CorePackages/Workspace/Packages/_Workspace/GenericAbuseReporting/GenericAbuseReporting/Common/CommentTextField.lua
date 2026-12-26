local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local useCursor = UIBlox.App.SelectionCursor.useCursor
local useStyle = UIBlox.Core.Style.useStyle

local function CommentTextField(props)
	local text, setText = React.useState("")
	local selectionImageObject = useCursor()
	local style = useStyle()
	local baseSize = style.Font.BaseSize
	local theme = style.Theme

	local callback = React.useCallback(function(state)
		local text2 = state.Text
		if state.TextFits then
			setText(text2)
			props.onUpdate(text2)
		else
			state.Text = text
		end
	end)

	return React.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 60),
		BackgroundTransparency = if props.backgroundTransparency ~= nil
			then props.backgroundTransparency
			else style.Theme.BackgroundDefault.Transparency,
		BackgroundColor3 = props.backgroundColor3 or style.Theme.BackgroundDefault.Color,
		LayoutOrder = props.layoutOrder,
		AutomaticSize = Enum.AutomaticSize.Y,
	}, {
		UIPadding = React.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, 10),
			PaddingRight = UDim.new(0, 10),
			PaddingTop = UDim.new(0, 10),
			PaddingBottom = UDim.new(0, 10),
		}),
		UICorner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
		CommentField = React.createElement("TextBox", {
			Size = UDim2.new(1, 0, 0, 40),
			AutomaticSize = Enum.AutomaticSize.Y,
			Position = UDim2.new(0, 0, 0, 0),
			AnchorPoint = Vector2.new(0, 0),
			BackgroundColor3 = props.backgroundColor3 or theme.BackgroundDefault.Color,
			PlaceholderText = props.placeholderText,
			FontFace = normalizeFontFace(style.Tokens.Typography.BodyLarge.Font),
			SelectionImageObject = selectionImageObject,
			Text = props.text,
			TextSize = baseSize,
			TextColor3 = theme.TextDefault.Color,
			TextTransparency = theme.TextDefault.Transparency,
			TextXAlignment = props.textXAlignment or Enum.TextXAlignment.Left,
			TextYAlignment = props.textYAlignment or Enum.TextYAlignment.Top,
			BackgroundTransparency = 1,
			BorderSizePixel = 0,
			LayoutOrder = 1,
			RichText = false,
			MultiLine = true,
			TextWrapped = true,
			TextTruncate = Enum.TextTruncate.SplitWord,
			ClearTextOnFocus = false,
			OverlayNativeInput = true,
			ClipsDescendants = true,
			Interactable = props.interactable,
			[React.Change.Text] = callback,
		}),
	})
end

return CommentTextField