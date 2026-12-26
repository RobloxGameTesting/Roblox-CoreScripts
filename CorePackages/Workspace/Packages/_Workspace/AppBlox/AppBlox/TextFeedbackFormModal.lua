local AppBlox = script:FindFirstAncestor("AppBlox")
local parent = AppBlox.Parent

local CentralOverlay = require(parent.CentralOverlay)
local Foundation = require(parent.Foundation)
local normalizeFontFace = Foundation.Utility.normalizeFontFace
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
local Dialog = Foundation.Dialog
local useTokens = Foundation.Hooks.useTokens
local useLocalization = Localization.Hooks.useLocalization
local NavigateDown = NavigationRodux.Thunks.NavigateDown
local FFlagSignalsNavP3Dispatch = SharedFlags.FFlagSignalsNavP3Dispatch

local defineFastFlag = game:DefineFastFlag("LuaAppTextFeedbackFormModalStandardInput", false)

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local useDispatch = RoactUtils.Hooks.RoactRodux.useDispatch
local AppPage = RobloxAppEnums.AppPage
local useAppPolicy = UniversalAppPolicy.useAppPolicy
local urlBuilder = UrlBuilder.UrlBuilder

local function TextFeedbackFormModal(props)
	local dispatch = useDispatch()
	local tokens = useTokens()
	local localization = useLocalization({
		submitText = "CommonUI.Controls.Action.Submit",
		defaultPlaceholderText = "Feature.GameDetails.Label.TellUsMorePlaceholder",
		termsOfUseText = {
			"Feature.GameDetails.Message.AnonymousFeedbackTermsOfUse",
			underlineStart = "<u>",
			underlineEnd = "</u>",
		},
	})

	local ref = React.useRef("")
	local state, setState = React.useState(false)

	local callback = React.useCallback(function(flag: boolean?)
		dispatch(CloseCentralOverlay())

		if props.onClose then
			props.onClose(flag)
		end
	end, { dispatch, props.onClose })

	local callback2 = React.useCallback(function(guiObject)
		if not guiObject then
			return
		end

		if guiObject.Text:len() > 500 then
			guiObject.Text = guiObject.Text:sub(1, 500)
		end

		ref.current = guiObject.Text
		setState(guiObject.Text:len() >= 10)
	end, {})

	local onActivated = React.useCallback(function()
		if not state then
			return
		end

		callback(true)
		props.onSubmit(ref.current)
	end, { state, props.onSubmit, callback })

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

			callback(false)
		end,
		{
			dispatch,
			callback,
		}
	)

	local onClose = React.useCallback(function()
		callback(false)
	end, { callback })

	return React.createElement(Dialog.Root, {
		onClose = onClose,
		hasBackdrop = true,
	}, {
		DialogTitle = React.createElement(Dialog.Title, { text = props.dialogTitle }),

		DialogText = if props.dialogText
			then React.createElement(Dialog.Text, {
				Text = props.dialogText,
				LayoutOrder = 2,
			})
			else nil,

		DialogContent = React.createElement(
			Dialog.Content,
			{ LayoutOrder = 3 },
			{
				TextBoxContainer = React.createElement("Frame", {
					AutomaticSize = Enum.AutomaticSize.Y,
					BackgroundColor3 = if defineFastFlag then nil else tokens.Color.Shift.Shift_200.Color3,
					BackgroundTransparency = if defineFastFlag then 1 else tokens.Color.Shift.Shift_200.Transparency,
					BorderSizePixel = 0,
					Size = UDim2.fromScale(1, 0),
				}, {
					InputBox = React.createElement("TextBox", {
						AutomaticSize = Enum.AutomaticSize.Y,
						BackgroundTransparency = 1,
						ClearTextOnFocus = false,
						FontFace = normalizeFontFace(
							if defineFastFlag then tokens.Typography.BodyMedium.Font else tokens.Typography.CaptionMedium.Font
						),
						LineHeight = if defineFastFlag
							then tokens.Typography.BodyMedium.LineHeight
							else tokens.LineHeight.LineHeight_140,
						MultiLine = true,
						PlaceholderColor3 = tokens.Color.Content.Muted.Color3,
						PlaceholderText = props.placeholderText or localization.defaultPlaceholderText,
						Size = UDim2.new(1, 0, 0, tokens.Size.Size_1000),
						Text = ref.current,
						TextColor3 = if defineFastFlag
							then tokens.Color.Content.Emphasis.Color3
							else tokens.Color.Content.Default.Color3,
						TextSize = if defineFastFlag
							then tokens.Typography.BodyMedium.FontSize
							else tokens.Typography.CaptionMedium.FontSize,
						TextTransparency = if defineFastFlag
							then tokens.Color.Content.Emphasis.Transparency
							else tokens.Color.Content.Default.Transparency,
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

					UIStroke = if defineFastFlag
						then React.createElement("UIStroke", {
							Color = tokens.Color.Stroke.Emphasis.Color3,
							Transparency = tokens.Color.Stroke.Emphasis.Transparency,
							Thickness = tokens.Stroke.Standard,
							BorderStrokePosition = Enum.BorderStrokePosition.Inner,
						})
						else nil,
				}),
			}
		),

		DialogActions = React.createElement(Dialog.Actions, {
			actions = {
				{
					isDisabled = not state,
					onActivated = onActivated,
					text = localization.submitText,
					variant = props.buttonVariant or ButtonVariant.Standard,
				},
			},
			LayoutOrder = 4,
		}),

		DisclaimerText = if props.showTermsOfUseDisclaimer and appPolicy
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
	})
end

return React.memo(TextFeedbackFormModal)