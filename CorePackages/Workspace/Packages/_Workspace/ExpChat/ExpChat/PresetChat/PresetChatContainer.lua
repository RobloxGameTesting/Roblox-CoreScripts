local GuiService = game:GetService("GuiService")
local UserInputService = game:GetService("UserInputService")

local ExpChat = script:FindFirstAncestor("ExpChat")
local parent = ExpChat.Parent
local ExpChatShared = require(parent.ExpChatShared)
local Foundation = require(parent.Foundation)
local InputType = require(parent.InputType)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local SignalsReact = require(parent.SignalsReact)

local EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint = require(parent.SharedFlags).EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint

local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local Text = Foundation.Text
local GetPresetChatStore = require(ExpChat.Stores.GetPresetChatStore)
local GetMessagesStore = require(ExpChat.Stores.GetMessagesStore)
local GetTransparencyStore = require(ExpChat.Stores.GetTransparencyStore)
local Localization = require(ExpChat.Localization)
local PresetBorderlessGridButton = require(script.Parent.PresetBorderlessGridButton)
local PresetCooldownProvider = require(script.Parent.PresetCooldownProvider)
local PresetMessageButton = require(script.Parent.PresetMessageButton)
local PresetTrayKeyboardSelected = require(ExpChat.Actions.PresetTrayKeyboardSelected)
local Constants = require(ExpChat.PresetChat.Constants)
local setIsPresetTrayOpen = require(script.Parent.Thunks.setIsPresetTrayOpen)
local useOnEmojiActivated = require(script.Parent.useOnEmojiActivated)
local useOnPresetActivated = require(script.Parent.useOnPresetActivated)
local FFlagExpChatPresetChatGamepadEnabled = require(ExpChat.Flags.FFlagExpChatPresetChatGamepadEnabled)
local FFlagExpChatPresetChatTabMemory = require(ExpChat.Flags.FFlagExpChatPresetChatTabMemory)
local FFlagExpChatPresetTrayDismissAnalytics = require(ExpChat.Flags.FFlagExpChatPresetTrayDismissAnalytics)

local FFlagExpChatPresetTrayPresetOnlyDisclaimer = require(ExpChat.Flags.FFlagExpChatPresetTrayPresetOnlyDisclaimer)

local function PresetChatContainer(props)
	local tokens = Foundation.Hooks.useTokens()
	local presetChatStore = GetPresetChatStore(false)
	local dispatch = useDispatch()
	local signalState = SignalsReact.useSignalState(presetChatStore.getIsLoading)
	local signalState2 = SignalsReact.useSignalState(presetChatStore.getCategoryGroups)

	local signalState3 = SignalsReact.useSignalState(GetMessagesStore(false).getCanLocalUserChat)

	local localization = Localization.useLocalization({ footerDescription = "Feature.Chat.PresetChat.Disclaimer" })

	local closePresetTray = React.useCallback(function()
		setIsPresetTrayOpen(presetChatStore, false)
	end, { presetChatStore })

	local onActivated = React.useCallback(function()
		closePresetTray()
		dispatch(PresetTrayKeyboardSelected())

		ExpChatShared.Analytics:TelemetryLogEvent(ExpChatShared.Analytics.ExpChatPresetActionConfig, {
			event_type = Constants.Analytics.EventTypes.Click,
			component = Constants.Analytics.Components.PresetKeyboardIcon,
		}, ExpChatShared.Analytics.DefaultStandardizedFields)
	end, { closePresetTray, dispatch })

	local ref = React.useRef(nil)

	local categoryGroupId = signalState2 and #signalState2 > 0 and signalState2[1].categoryGroupId or ""
	local state, setState = React.useState(categoryGroupId)

	local categoryGroupId2

	if FFlagExpChatPresetChatTabMemory then
		local signalState4 = SignalsReact.useSignalState(presetChatStore.getSelectedGroupIndex)
		local v = signalState2 and signalState2[signalState4]
		categoryGroupId2 = if v then v.categoryGroupId else categoryGroupId
	else
		categoryGroupId2 = state
	end

	React.useEffect(function()
		if not FFlagExpChatPresetChatTabMemory and categoryGroupId2 == "" and categoryGroupId ~= "" then
			setState(categoryGroupId)
		end
	end, { categoryGroupId, categoryGroupId2 })

	local signalState4 = if FFlagExpChatPresetChatGamepadEnabled or FFlagExpChatPresetTrayDismissAnalytics
		then SignalsReact.useSignalState(presetChatStore.getIsTrayOpen)
		else nil

	React.useEffect(function()
		if FFlagExpChatPresetTrayDismissAnalytics and signalState4 and not signalState and categoryGroupId2 ~= "" then
			presetChatStore.markGroupViewed(categoryGroupId2)
		end
	end, { signalState4, signalState, categoryGroupId2, presetChatStore })

	local ref2 = React.useRef(nil)

	local function isValidSelection(current) -- 2 equivalent calls inferred from this helper
		if current == nil then
			return false
		end
		local success, result = pcall(function()
			return current:IsDescendantOf(game) and current:FindFirstAncestorOfClass("ScreenGui") ~= nil
		end)
		return success and result
	end

	React.useEffect(
		function()
			if FFlagExpChatPresetChatGamepadEnabled and not signalState4 then
				return
			end
			local current = ref.current
			if current == nil then
				return
			end
			local inputGroup = InputType.getInputGroup(UserInputService:GetLastInputType())
			if inputGroup ~= InputType.InputTypeConstants.Gamepad then
				return
			end
			if ref2.current == nil then
				if FFlagExpChatPresetChatGamepadEnabled then
					ref2.current = GuiService.SelectedCoreObject
				else
					ref2.current = GuiService.SelectedObject
				end
			end
			task.defer(function()
				if isValidSelection(current) then -- inferred equivalent call
					pcall(function()
						if FFlagExpChatPresetChatGamepadEnabled then
							GuiService.SelectedCoreObject = current
						else
							GuiService.SelectedObject = current
						end
					end)
				end
			end)
		end,
		if FFlagExpChatPresetChatGamepadEnabled then { categoryGroupId2, signalState4 } else { categoryGroupId2 }
	)

	React.useEffect(function()
		local transparencyStore = GetTransparencyStore(false)
		transparencyStore.setContextMenuOpen()
		return function()
			transparencyStore.clearContextMenuOpen()
			local current = ref2.current
			pcall(function()
				if isValidSelection(current) then -- inferred equivalent call
					if FFlagExpChatPresetChatGamepadEnabled then
						GuiService.SelectedCoreObject = current
					else
						GuiService.SelectedObject = current
					end
				elseif FFlagExpChatPresetChatGamepadEnabled then
					GuiService.SelectedCoreObject = nil
				else
					GuiService.SelectedObject = nil
				end
			end)
			ref2.current = nil
		end
	end, {})

	local onActivated2 = useOnPresetActivated({
		textChannel = props.textChannel,
		closePresetTray = closePresetTray,
	})

	local onActivated3 = useOnEmojiActivated({
		textChannel = props.textChannel,
		onSendChat = props.onSendChat,
		onSendGlobalChat = props.onSendGlobalChat,
		closePresetTray = closePresetTray,
	})

	if signalState then
		return React.createElement(Foundation.Text, {
			Text = "Loading presets...",
			tag = "size-full text-body-medium content-muted",
		})
	end

	if not signalState2 or #signalState2 == 0 then
		return nil
	end

	local foundState
	for _, state2 in signalState2 do
		if state2.categoryGroupId == categoryGroupId2 then
			foundState = state2
			break
		end
	end

	local fontStyle = {
		Font = Enum.Font.BuilderSansBold,
		FontSize = tokens.FontSize.FontSize_300,
		LineHeight = 1.4,
	}

	local children = {}
	local first = true
	local flag = not FFlagExpChatPresetTrayPresetOnlyDisclaimer
	if foundState then
		for layoutOrder, category in foundState.categories do
			local children2 = {}

			for layoutOrder2, v in if EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint then category.contents else category.messages do
				if not EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint or v.kind == "Preset" then
					flag = true
				end
				if EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint and v.kind == "Emoji" then
					children2["Emoji_" .. v.emoteId] = React.createElement(PresetBorderlessGridButton, {
						unicode = v.unicode,
						layoutOrder = layoutOrder2,
						onActivated = onActivated3,
						buttonRef = if first then ref else nil,
					})
				else
					children2["Msg_" .. v.presetId] = React.createElement(PresetMessageButton, {
						presetId = v.presetId,
						text = if EngineFeaturePresetChatUseExpressionTrayOptionsEndpoint then v.text else v.value,
						layoutOrder = layoutOrder2,
						onActivated = onActivated2,
						buttonRef = if first then ref else nil,
					})
				end
				first = false
			end

			children["Category_" .. category.categoryId] = React.createElement(Foundation.View, {
				LayoutOrder = layoutOrder,
				tag = "col gap-small size-full-0 auto-y",
			}, {
				Header = React.createElement(Foundation.Text, {
					LayoutOrder = 1,
					Text = category.name or category.categoryId,
					tag = "size-full-0 auto-y text-align-x-left content-default",
					fontStyle = fontStyle,
				}),
				Pills = React.createElement(Foundation.View, {
					LayoutOrder = 2,
					tag = "size-full-0 auto-y",
					layout = {
						FillDirection = Enum.FillDirection.Horizontal,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, tokens.Padding.Small),
						Wraps = true,
					},
				}, children2),
			})
		end
		if flag then
			children.Footer = React.createElement(Text, {
				LayoutOrder = #foundState.categories + 1,
				Text = localization.footerDescription,
				TextWrapped = true,
				tag = "size-full-0 auto-y text-body-small text-align-x-left content-muted",
			})
		end
	end

	local children2 = {
		Layout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, tokens.Padding.XLarge),
			VerticalAlignment = Enum.VerticalAlignment.Bottom,
		}),
	}
	local flag2 = #signalState2 > 1
	for k, state2 in signalState2 do
		local categoryGroupId3 = state2.categoryGroupId
		local flag3 = categoryGroupId3 == categoryGroupId2

		local textStyle
		if flag3 or not flag2 then
			textStyle = tokens.Color.Content.Emphasis
		else
			textStyle = tokens.Color.Content.Muted
		end
		local props2 = {
			AutomaticSize = Enum.AutomaticSize.X,
			Size = UDim2.new(0, 0, 0, 36),
			LayoutOrder = k,
			Text = state2.name or categoryGroupId3,
			fontStyle = tokens.Typography.LabelMedium,
			textStyle = textStyle,
			TextXAlignment = Enum.TextXAlignment.Center,
			TextYAlignment = Enum.TextYAlignment.Center,
		}

		local children3
		if flag3 and flag2 then
			children3 = {
				Indicator = React.createElement("Frame", {
					AnchorPoint = Vector2.new(0.5, 1),
					Position = UDim2.new(0.5, 0, 1, 0),
					Size = UDim2.new(1, 0, 0, 2),
					BackgroundColor3 = tokens.Color.Content.Emphasis.Color3,
					BorderSizePixel = 0,
				}),
			}
		end

		if flag2 then
			function props2.onActivated()
				if FFlagExpChatPresetChatTabMemory then
					presetChatStore.setSelectedGroupIndex(k)
				else
					setState(categoryGroupId3)
				end
			end
		end
		children2["Tab_" .. categoryGroupId3] = React.createElement(Text, props2, children3)
	end

	local children3 = {
		Layout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Horizontal,
			SortOrder = Enum.SortOrder.LayoutOrder,
			VerticalAlignment = Enum.VerticalAlignment.Center,
			HorizontalFlex = Enum.UIFlexAlignment.SpaceBetween,
		}),
		Padding = React.createElement("UIPadding", {
			PaddingLeft = UDim.new(0, tokens.Padding.Large),
			PaddingRight = UDim.new(0, tokens.Padding.Large),
			PaddingTop = UDim.new(0, tokens.Padding.XSmall),
		}),
		TabsGroup = React.createElement("Frame", {
			LayoutOrder = 1,
			AutomaticSize = Enum.AutomaticSize.XY,
			Size = UDim2.fromScale(0, 0),
			BackgroundTransparency = 1,
		}, children2),
		KeyboardButton = if signalState3 and props.shouldShowKeyboardButton
			then React.createElement(Foundation.IconButton, {
				LayoutOrder = 2,
				icon = {
					name = "keyboard",
					variant = "Regular",
				},
				variant = Foundation.Enums.ButtonVariant.Utility,
				size = Foundation.Enums.InputSize.Small,
				isCircular = true,
				isDisabled = false,
				onActivated = onActivated,
			})
			else nil,
	}

	return React.createElement(
		PresetCooldownProvider,
		{},
		React.createElement("Frame", {
			Size = UDim2.fromScale(1, 1),
			BackgroundTransparency = 1,
		}, {
			RootLayout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
			}),
			TabRow = React.createElement("Frame", {
				LayoutOrder = 1,
				AutomaticSize = Enum.AutomaticSize.Y,
				Size = UDim2.fromScale(1, 0),
				BackgroundTransparency = 1,
			}, children3),
			TabRowBaseline = React.createElement("Frame", {
				LayoutOrder = 2,
				Size = UDim2.new(1, 0, 0, 1),
				BackgroundColor3 = tokens.Color.Stroke.Default.Color3,
				BackgroundTransparency = tokens.Color.Stroke.Default.Transparency,
				BorderSizePixel = 0,
			}),
			Scroll = React.createElement(Foundation.ScrollView, {
				LayoutOrder = 3,
				tag = "grow size-full-0",
				scroll = {
					scrollBarVisibility = Foundation.Enums.ScrollBarVisibility.Always,
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					CanvasSize = UDim2.new(0, 0, 0, 0),
				},
			}, {
				Categories = React.createElement(Foundation.View, {
					tag = "size-full-0 auto-y",
					layout = {
						FillDirection = Enum.FillDirection.Vertical,
						SortOrder = Enum.SortOrder.LayoutOrder,
						Padding = UDim.new(0, tokens.Padding.Large),
					},
					padding = {
						top = UDim.new(0, tokens.Padding.Large),
						bottom = UDim.new(0, tokens.Padding.Large),
						left = UDim.new(0, tokens.Padding.Large),
						right = UDim.new(0, tokens.Padding.Large),
					},
				}, children),
			}),
		})
	)
end

return React.memo(PresetChatContainer)