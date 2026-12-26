local TextChatService = game:GetService("TextChatService")

local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent

local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local useCursor = UIBlox.App.SelectionCursor.useCursor

local Localization = require(ExpChat.Localization)
local Config = require(ExpChat.Config)
local useInterpolatedClientSettings = require(ExpChat.ClientSettings.useInterpolatedClientSettings)

local enableChatButtonTelemetryEnabled = game:GetEngineFeature("EnableChatButtonTelemetryEnabled")

local FFlagExpChatNewInputBar = require(ExpChat.Flags.FFlagExpChatNewInputBar)

local function setTransparency(backgroundTransparency, transparencyValue) -- 3 equivalent calls inferred from this helper
	return transparencyValue:map(function(value: number)
		return backgroundTransparency + value * (1 - backgroundTransparency)
	end)
end

local function EnableChatButton(props)
	local selectionImageObject = useCursor()

	local isSpatialUIEnabled = props.isSpatialUIEnabled
	local chatWindowSettings = props.chatWindowSettings

	local backgroundTransparency = useInterpolatedClientSettings(chatWindowSettings).BackgroundTransparency
	local backgroundColor3 = useInterpolatedClientSettings(chatWindowSettings).BackgroundColor3

	React.useEffect(function()
		if enableChatButtonTelemetryEnabled and props.visible then
			TextChatService:SendEnableChatButtonShown()
		end
	end, { props.visible })

	return React.createElement("Frame", {
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundColor3 = backgroundColor3,
		BackgroundTransparency =
			if FFlagExpChatNewInputBar then 1 else setTransparency(backgroundTransparency, props.transparencyValue), -- inferred equivalent call
		BorderSizePixel = 0,
		LayoutOrder = props.LayoutOrder,
		Size = UDim2.fromScale(1, 0),
		Visible = props.visible,
		ZIndex = 2,
		[React.Event.MouseEnter] = props.onHovered,
		[React.Event.MouseLeave] = props.onUnhovered,
	}, {
		UIPadding = React.createElement("UIPadding", {
			PaddingLeft = if FFlagExpChatNewInputBar then nil else UDim.new(0, 8),
			PaddingRight = if FFlagExpChatNewInputBar then nil else UDim.new(0, 8),
			PaddingTop = props.addTopPadding and UDim.new(0, 8) or UDim.new(0, 0),
			PaddingBottom = UDim.new(0, 1),
		}),
		EnableChatButton = React.createElement("TextButton", {
			AutomaticSize = Enum.AutomaticSize.XY,
			BackgroundColor3 = Config.EnableChatButtonBackgroundColor,
			BackgroundTransparency = setTransparency( -- inferred equivalent call
				Config.EnableChatButtonBackgroundTransparency,
				props.transparencyValue
			),

			Size = UDim2.fromScale(1, 0),
			FontFace = Config.EnableChatButtonFontFace,
			Selectable = true,
			SelectionImageObject = selectionImageObject,
			Text = if props.EnableChatButtonText ~= nil and props.EnableChatButtonText ~= ""
				then props.EnableChatButtonText
				else "Unlock chat",

			TextColor3 = Config.ChatInputBarTextColor3,
			TextSize =
				if isSpatialUIEnabled then Config.ChatInputBarSpatialPanelTextSize else Config.ChatInputBarTextSize,
			TextTransparency = setTransparency(0, props.transparencyValue), -- inferred equivalent call
			TextWrapped = true,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
			ZIndex = 2,
			[React.Event.Activated] = function()
				if enableChatButtonTelemetryEnabled then
					TextChatService:SendEnableChatButtonClicked()
				end
				props.onActivated()
			end,
		}, {
			Corner = React.createElement("UICorner", { CornerRadius = UDim.new(0, 8) }),
			UIPadding = React.createElement("UIPadding", {
				PaddingBottom = UDim.new(0, 10),
				PaddingLeft = UDim.new(0, 10),
				PaddingRight = UDim.new(0, 10),
				PaddingTop = UDim.new(0, 10),
			}),
		}),
	})
end

return Localization.connect(function()
	return { EnableChatButtonText = "CoreScripts.TextChat.EnableChatButton.Label.UnlockChat" }
end)(EnableChatButton)