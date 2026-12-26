local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent

local CentralOverlay = require(parent.CentralOverlay)
local Cryo = require(parent.Cryo)
local Foundation = require(parent.Foundation)
local Localization = require(parent.Localization)
local NavigationRodux = require(parent.NavigationRodux)
local React = require(parent.React)
local RoactUtils = require(parent.RoactUtils)
local RobloxAppEnums = require(parent.RobloxAppEnums)
local SharedFlags = require(parent.SharedFlags)
local UniversalAppPolicy = require(parent.UniversalAppPolicy)
local UrlBuilder = require(parent.UrlBuilder)

local CloseCentralOverlay = CentralOverlay.Thunks.CloseCentralOverlay
local ButtonVariant = Foundation.Enums.ButtonVariant
local Checkbox = Foundation.Checkbox
local Dialog = Foundation.Dialog
local Text = Foundation.Text
local useStyleTags = Foundation.Hooks.useStyleTags
local useTokens = Foundation.Hooks.useTokens
local normalizeFontFace = Foundation.Utility.normalizeFontFace
local useLocalization = Localization.Hooks.useLocalization
local NavigateDown = NavigationRodux.Thunks.NavigateDown
local FFlagSignalsNavP3Dispatch = SharedFlags.FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local AppPage = RobloxAppEnums.AppPage
local useAppPolicy = UniversalAppPolicy.useAppPolicy
local urlBuilder = UrlBuilder.UrlBuilder

local FFlagLuaAppMakeDisclaimerOptInForFeedbackForm = SharedFlags.FFlagLuaAppMakeDisclaimerOptInForFeedbackForm
local FFlagLuaAppNotInterestedFeedbackFormTelemetry = SharedFlags.FFlagLuaAppNotInterestedFeedbackFormTelemetry

local defineFastFlag = game:DefineFastFlag("LuaAppCheckboxFeedbackFormTitleTextWrapping", false)

local defineFastFlag2 = game:DefineFastFlag("LuaAppCheckboxFeedbackFormTextBoxSpacing", false)

local function CheckboxFeedbackFormModal(props)
	local dispatch = useDispatch()
	local tokens = useTokens()
	local localization = useLocalization({
		submitText = "CommonUI.Controls.Action.Submit",
		otherPlaceholderText = "Feature.GameDetails.Label.TellUsMorePlaceholder",
		termsOfUseText = {
			"Feature.GameDetails.Message.AnonymousFeedbackTermsOfUse",
			underlineStart = "<u>",
			underlineEnd = "</u>",
		},
	})

	local callback = React.useCallback(function(flag: boolean?)
		dispatch(CloseCentralOverlay())
		if FFlagLuaAppNotInterestedFeedbackFormTelemetry and props.onClose then
			props.onClose(flag)
		end
	end, { dispatch, props.onClose })

	local state, setState = React.useState({})

	local result = React.useMemo(function()
		return Cryo.List.map(props.checkboxItems, function(checkboxItem, layoutOrder: number)
			local id = checkboxItem.id
			return React.createElement(Checkbox, {
				label = checkboxItem.text,
				isChecked = if state[id] then true else false,
				LayoutOrder = layoutOrder,
				onActivated = function()
					local clone = table.clone(state)
					if clone[id] then
						clone[id] = false
					else
						clone[id] = true
					end
					setState(clone)
				end,
			})
		end)
	end, { props.checkboxItems, state })

	local v, v2 = React.useMemo(function()
		local flag = false
		local flag2 = false
		for _, checkboxItem in props.checkboxItems do
			if state[checkboxItem.id] then
				if checkboxItem.triggersOtherTextbox then
					flag2 = true
				else
					flag = true
				end
			end
		end
		return flag, flag2
	end, { props.checkboxItems, state })

	local styleTags = useStyleTags(defineFastFlag2 and v2 and "padding-bottom-large" or nil)

	local ref = React.useRef("")
	local state2, setState2 = React.useState(false)
	local v3 = if v2 and not state2 then false elseif v or v2 and state2 then true else false

	local callback2 = React.useCallback(function(guiObject)
		if not guiObject then
			return
		end
		if guiObject.Text:len() > 500 then
			guiObject.Text = guiObject.Text:sub(1, 500)
		end
		ref.current = guiObject.Text
		setState2(guiObject.Text:len() >= 10)
	end, {})

	local onActivated = React.useCallback(function()
		if not v3 then
			return
		end
		callback(if FFlagLuaAppNotInterestedFeedbackFormTelemetry then true else nil)
		props.onSubmit(state, ref.current)
	end, { v3, props.onSubmit, state, callback })

	local appPolicy = useAppPolicy(function(p)
		return p.getWebViewSupport()
	end)

	local callback3 = React.useCallback(
		function()
			local v = {
				name = AppPage.GenericWebPage,
				detail = urlBuilder.static.about.terms(),
				extraProps = { title = "" },
			}

			if FFlagSignalsNavP3Dispatch then
				navigationCommands.down(navigationCommands.fromLegacyPage(v), nil)
			else
				dispatch(NavigateDown(v, nil))
			end
			callback(if FFlagLuaAppNotInterestedFeedbackFormTelemetry then false else nil)
		end,
		{
			dispatch,
			callback,
		}
	)

	local v4 = if FFlagLuaAppNotInterestedFeedbackFormTelemetry
		then React.useCallback(function()
			callback(false)
		end, { callback })
		else nil

	return React.createElement(
		Dialog.Root,
		{
			onClose = if FFlagLuaAppNotInterestedFeedbackFormTelemetry then v4 else callback,
			hasBackdrop = true,
		},
		{
			DialogTitle =
				if props.dialogTitle then React.createElement(Dialog.Title, {
					text = props.dialogTitle,
				}) else nil,

			DialogText = React.createElement(Dialog.Text, {
				Text = props.dialogText,
				LayoutOrder = 2,
			}),

			DialogContent = React.createElement(
				Dialog.Content,
				{ LayoutOrder = 3 },
				{
					CheckboxListWrapper = React.createElement(
						"Frame",
						{
							AutomaticSize = Enum.AutomaticSize.Y,
							BackgroundTransparency = 1,
							BorderSizePixel = 0,
							LayoutOrder = 1,
							Size = UDim2.fromScale(1, 0),
							[React.Tag] = styleTags,
						},
						Cryo.Dictionary.union(result, {
							Title = React.createElement(Text, {
								AutomaticSize = Enum.AutomaticSize.Y,
								fontStyle = tokens.Typography.TitleLarge,
								LayoutOrder = 0,
								Size = UDim2.fromScale(1, 0),
								Text = props.checkboxListTitle,
								TextWrapped = if defineFastFlag then true else nil,
								TextXAlignment = Enum.TextXAlignment.Left,
							}),

							UIListLayout = React.createElement("UIListLayout", {
								FillDirection = Enum.FillDirection.Vertical,
								HorizontalAlignment = Enum.HorizontalAlignment.Left,
								Padding = UDim.new(0, tokens.Padding.Medium),
								SortOrder = Enum.SortOrder.LayoutOrder,
								VerticalAlignment = Enum.VerticalAlignment.Top,
							}),
						})
					),

					OtherTextBoxContainer = if v2
						then React.createElement("Frame", {
							AutomaticSize = Enum.AutomaticSize.Y,
							BackgroundColor3 = tokens.Color.Shift.Shift_200.Color3,
							BackgroundTransparency = tokens.Color.Shift.Shift_200.Transparency,
							BorderSizePixel = 0,
							LayoutOrder = 2,
							Size = UDim2.fromScale(1, 0),
						}, {
							InputBox = React.createElement("TextBox", {
								AutomaticSize = Enum.AutomaticSize.Y,
								BackgroundTransparency = 1,
								ClearTextOnFocus = false,
								FontFace = normalizeFontFace(tokens.Typography.CaptionMedium.Font),
								LineHeight = tokens.LineHeight.LineHeight_140,
								MultiLine = true,
								PlaceholderColor3 = tokens.Color.Content.Muted.Color3,
								PlaceholderText = localization.otherPlaceholderText,
								Size = UDim2.new(1, 0, 0, tokens.Size.Size_1000),
								Text = ref.current,
								TextColor3 = tokens.Color.Content.Default.Color3,
								TextSize = tokens.Typography.CaptionMedium.FontSize,
								TextTransparency = tokens.Color.Content.Default.Transparency,
								TextTruncate = Enum.TextTruncate.SplitWord,
								TextWrapped = true,
								TextXAlignment = Enum.TextXAlignment.Left,
								TextYAlignment = Enum.TextYAlignment.Top,
								[React.Change.Text] = callback2,
							}, {
								UISizeConstraint = React.createElement("UISizeConstraint", {
									MaxSize = Vector2.new(math.huge, tokens.Size.Size_3000),
								}),
							}),

							UIPadding = React.createElement("UIPadding", {
								PaddingBottom = UDim.new(0, tokens.Padding.Small),
								PaddingLeft = UDim.new(0, tokens.Padding.Small),
								PaddingRight = UDim.new(0, tokens.Padding.Small),
								PaddingTop = UDim.new(0, tokens.Padding.Small),
							}),

							UICorner = React.createElement("UICorner", {
								CornerRadius = UDim.new(0, tokens.Radius.Medium),
							}),
						})
						else nil,

					UIListLayout = React.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Vertical,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						Padding = UDim.new(0, tokens.Padding.XLarge),
						SortOrder = Enum.SortOrder.LayoutOrder,
						VerticalAlignment = Enum.VerticalAlignment.Top,
					}),
				}
			),

			DialogActions = React.createElement(Dialog.Actions, {
				actions = {
					{
						isDisabled = not v3,
						onActivated = onActivated,
						text = localization.submitText,
						variant = ButtonVariant.Standard,
					},
				},
				LayoutOrder = 4,
			}),

			DisclaimerText = if (not FFlagLuaAppMakeDisclaimerOptInForFeedbackForm or props.showTermsOfUseDisclaimer) and appPolicy
				then React.createElement("TextButton", {
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundTransparency = 1,
					Font = Enum.Font.BuilderSansMedium,
					LayoutOrder = 5,
					LineHeight = tokens.LineHeight.LineHeight_140,
					RichText = true,
					Size = UDim2.fromScale(1, 0),
					Text = localization.termsOfUseText,
					TextColor3 = tokens.Color.Content.Muted.Color3,
					TextSize = tokens.FontSize.FontSize_300,
					TextTransparency = tokens.Color.Content.Muted.Transparency,
					TextWrapped = true,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Top,
					[React.Event.Activated] = callback3,
				})
				else nil,
		}
	)
end

return React.memo(CheckboxFeedbackFormModal)