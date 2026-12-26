local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local EmojiList = require(parent.EmojiList)

local UIBlox = require(parent.UIBlox)
local useCursor = UIBlox.App.SelectionCursor.useCursor

local Config = require(ExpChat.Config)
local PresetEntryText = require(ExpChat.Autocomplete.PresetEntryText)
local highlightMatchedText = require(ExpChat.Autocomplete.highlightMatchedText)

local function AutocompleteEntryV2(props)
	local tokens = Foundation.Hooks.useTokens()
	local selectionImageObject = useCursor()
	local chatInputBarSettings = props.chatInputBarSettings
	local flag = props.layoutOrder == props.selectedIndex
	local size_1000 = tokens.Size.Size_1000

	local text = highlightMatchedText(
		props.result,
		props.query,
		chatInputBarSettings.TextColor3:Lerp(chatInputBarSettings.BackgroundColor3, 0.3)
	)
	if props.autocompleteType == "presets" then
		text = PresetEntryText.decorate(text, chatInputBarSettings.TextSize)
	end

	return React.createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = props.layoutOrder,
		Size = UDim2.new(1, 0, 0, size_1000),
		ZIndex = 2,
		[React.Event.MouseEnter] = props.onAutocompleteDropdownHover,
	}, {
		TextLabelButton = React.createElement("TextButton", {
			AutomaticSize = Enum.AutomaticSize.Y,
			BackgroundColor3 = if flag then Config.AutocompleteSelectedColor else nil,
			BackgroundTransparency = props.setTransparency(
				if flag then Config.AutocompleteSelectedTransparency else 1,
				props.transparencyValue
			),
			SelectionImageObject = selectionImageObject,
			Size = UDim2.new(1, 0, 0, size_1000),
			Text = "",
			ZIndex = 3,
			[React.Event.Activated] = props.onAutocompleteSelected,
		}, {
			UICorner = React.createElement("UICorner", {
				CornerRadius = UDim.new(0, tokens.Radius.Medium),
			}),
			UIPadding = React.createElement("UIPadding", {
				PaddingLeft = UDim.new(0, tokens.Padding.Small),
				PaddingRight = UDim.new(0, tokens.Padding.Small),
				PaddingTop = UDim.new(0, tokens.Padding.XSmall),
				PaddingBottom = UDim.new(0, tokens.Padding.XSmall),
			}),
			UIListLayout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Horizontal,
				Padding = UDim.new(0, tokens.Gap.Medium),
				SortOrder = Enum.SortOrder.LayoutOrder,
				VerticalAlignment = Enum.VerticalAlignment.Center,
			}),
			EmojiLabel = if props.autocompleteType == "emojis"
				then React.createElement("TextLabel", {
					AutomaticSize = Enum.AutomaticSize.XY,
					BackgroundTransparency = 1,
					FontFace = chatInputBarSettings.FontFace,
					LayoutOrder = 1,
					Size = UDim2.fromOffset(tokens.Size.Size_600, 0),
					Text = EmojiList[props.result].base,
					TextColor3 = chatInputBarSettings.TextColor3,
					TextSize = chatInputBarSettings.TextSize,
					TextStrokeColor3 = chatInputBarSettings.TextStrokeColor3,
					TextStrokeTransparency = props.setTransparency(
						chatInputBarSettings.TextStrokeTransparency,
						props.transparencyValue
					),
					TextTransparency = props.setTransparency(0, props.transparencyValue),
					ZIndex = 2,
				})
				else nil,

			TextLabel = React.createElement("TextLabel", {
				AutomaticSize = Enum.AutomaticSize.Y,
				BackgroundTransparency = 1,
				FontFace = chatInputBarSettings.FontFace,
				LayoutOrder = 2,
				RichText = true,
				Size = UDim2.new(),
				Text = text,
				TextColor3 = chatInputBarSettings.TextColor3,
				TextSize = chatInputBarSettings.TextSize,
				TextStrokeColor3 = chatInputBarSettings.TextStrokeColor3,
				TextStrokeTransparency = props.setTransparency(
					chatInputBarSettings.TextStrokeTransparency,
					props.transparencyValue
				),
				TextTransparency = props.setTransparency(0, props.transparencyValue),
				TextWrapped = true,
				TextXAlignment = Enum.TextXAlignment.Left,
				ZIndex = 2,
			}, {
				UIFlexItem = React.createElement("UIFlexItem", { FlexMode = Enum.UIFlexMode.Fill }),
			}),
		}),
	})
end

return AutocompleteEntryV2