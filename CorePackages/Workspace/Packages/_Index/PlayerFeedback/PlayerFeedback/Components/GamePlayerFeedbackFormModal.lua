local PlayerFeedback = script:FindFirstAncestor("PlayerFeedback")
local parent = PlayerFeedback.Parent
local React = require(parent.React)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local Checkbox = Foundation.Checkbox
local normalizeFontFace = Foundation.Utility.normalizeFontFace

local useStyle = UIBlox.Core.Style.useStyle
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local PartialPageModal = UIBlox.App.Dialog.Modal.PartialPageModal
local VerticalScrollView = UIBlox.App.Container.VerticalScrollView

local ButtonStack = UIBlox.App.Button.ButtonStack
local Cryo = require(parent.Cryo)
local ArgCheck = require(parent.ArgCheck)
local t = require(parent.t)
local closeCentralOverlay = require(parent.CentralOverlay).Thunks.CloseCentralOverlay
local useSelector = require(parent.RoactUtils).Hooks.RoactRodux.useSelector
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useRoactService = require(parent.RobloxAppHooks).useRoactService
local RoactServiceTags = require(parent.RoactServiceTags)
local AppEventIngestService = RoactServiceTags.AppEventIngestService
local RoactNetworking = RoactServiceTags.RoactNetworking
local ToastRodux = require(parent.ToastRodux)
local setNetworkingErrorToast = require(parent.RobloxAppToastsRodux).Thunks.SetNetworkingErrorToast
local SetCurrentToastMessage = ToastRodux.Actions.SetCurrentToastMessage
local navigateDown = require(parent.NavigationRodux).Thunks.NavigateDown
local FFlagSignalsNavP3Dispatch = require(parent.SharedFlags).FFlagSignalsNavP3Dispatch

local navigationCommands =
	if FFlagSignalsNavP3Dispatch then require(parent.RobloxAppNavigation).NavigationCommands else nil

local AppPage = require(parent.RobloxAppEnums).AppPage
local UrlBuilder = require(parent.UrlBuilder).UrlBuilder
local GetFFlagEdpPlayerFeedbackCommentsOnly = require(parent.SharedFlags).GetFFlagEdpPlayerFeedbackCommentsOnly
local UserInputService = game:GetService("UserInputService")
local SubmitGamePlayerFeedback = require(PlayerFeedback.Thunks.SubmitGamePlayerFeedback)
local Types = require(PlayerFeedback.Types)
local PlayerFeedbackEvents = require(PlayerFeedback.Analytics.Events.PlayerFeedbackEvents)

local AbuseVector = require(parent.GenericAbuseReporting.AbuseVector)
local OpenDynamicAbuseReport = require(parent.GenericAbuseReporting.OpenDynamicAbuseReport)

local FFlagEnableAbuseReportRevampFlow = require(parent.SharedFlags).FFlagEnableAbuseReportRevampFlow
local defineFastFlag = game:DefineFastFlag("EnableAbuseReportRevampFeedback", false)
local FFlagAddThumbnailSelectorReport = require(parent.SharedFlags).FFlagAddThumbnailSelectorReport
local defineFastFlag2 = game:DefineFastFlag("AddThumbnailReportToPlayerFeedback", false)

local useState = React.useState
local useEffect = React.useEffect

local function CategoryCheckboxes(props)
	local category = props.category
	local selectedCategoryIds = props.selectedCategoryIds
	local onOptionSelected = props.onOptionSelected

	local children = {
		layout = React.createElement("UIListLayout", { SortOrder = Enum.SortOrder.LayoutOrder }),
		padding = React.createElement("UIPadding", { PaddingLeft = UDim.new(0, -8) }),
	}
	local callback = React.useCallback(function(p)
		return function(flag)
			local v = if flag
				then Cryo.List.join(selectedCategoryIds, { p })
				else Cryo.List.filter(selectedCategoryIds, function(selectedCategoryId)
					return selectedCategoryId ~= p
				end)

			onOptionSelected(v)
		end
	end, { selectedCategoryIds })

	for layoutOrder, option in ipairs(category.options) do
		children["Checkbox" .. layoutOrder] = React.createElement(Checkbox, {
			label = option.label,
			isChecked = Cryo.List.find(selectedCategoryIds, option.id) ~= nil,
			onActivated = callback(option.id),
			LayoutOrder = layoutOrder,
		})
	end
	return React.createElement("Frame", {
		BackgroundTransparency = 1,
		AutomaticSize = Enum.AutomaticSize.Y,
		LayoutOrder = props.layoutOrder,
		Size = UDim2.new(1, 0, 0, 0),
	}, children)
end

local function getTextLength(text: string) -- 6 equivalent calls inferred from this helper
	return if utf8.len(text) then utf8.len(utf8.nfcnormalize(text)) else string.len(text)
end

local wrapped = ArgCheck.wrap(t.interface({
	closeCentralOverlayThunk = t.callback,
	universeId = t.string,
	playerFeedbackMetadata = t.strictInterface({
		rootPlaceId = t.string,
		canSubmitReview = t.boolean,
		canSubmitComment = t.boolean,
		categoryType = t.string,
		category = t.interface({
			type = t.string,
			label = t.string,
			allows_multiple_selections = t.boolean,
			options = t.array(t.interface({
				id = t.string,
				label = t.string,
			})),
		}),
		comment = t.interface({
			label = t.string,
			placeholder_text = t.string,
			minimum_length = t.number,
			maximum_length = t.number,
		}),
		metadata = t.interface({
			disclaimer_label = t.string,
			submit_button_label = t.string,
			form_title_label = t.string,
		}),
	}),
	onSubmitted = t.optional(t.callback),
}))

local function GamePlayerFeedbackFormModal(props)
	assert(wrapped(props))

	local style = useStyle()
	local dispatch = useDispatch()
	local roactService = useRoactService(RoactNetworking)
	local roactService2 = useRoactService(AppEventIngestService)
	local tokens = style.Tokens

	local screenSize = useSelector(function(p)
		return p.ScreenSize
	end)
	local result = useSelector(function(p)
		local globalGuiInset = p.GlobalGuiInset
		return globalGuiInset and globalGuiInset.bottom or 0
	end)
	local state, setState = useState(false)
	local state2, setState2 = useState(0)
	local yOffset = state and -state2 + result or 0
	local v = if state then 0 else 48
	local state3, setState3 = useState(0)
	local ref = React.useRef(nil)
	local ref2 = React.useRef(nil)
	local y = screenSize.Y - state2 - 48 - 48 - 48 - v

	local playerFeedbackMetadata = props.playerFeedbackMetadata
	local categoryType = playerFeedbackMetadata.categoryType
	local category = playerFeedbackMetadata.category
	local metadata = playerFeedbackMetadata.metadata
	local comment = playerFeedbackMetadata.comment
	local rootPlaceId = playerFeedbackMetadata.rootPlaceId

	local text, setText = useState("")
	local v2 = if GetFFlagEdpPlayerFeedbackCommentsOnly() then { "Other" } else {}
	local selectedCategoryIds, setSelectedCategoryIds = useState(v2)
	local v3 = playerFeedbackMetadata.canSubmitComment and #selectedCategoryIds > 0
	local text2, setText2 = useState(nil)

	local localization = useLocalization({
		commentTooLongMessage = {
			"PlayerFeedbacks.VoteForm.Message.MaxLengthCharacters",
			count = comment.maximum_length,
		},
		commentTooShortMessage = {
			"PlayerFeedbacks.VoteForm.Message.MinLengthCharacters",
			count = comment.minimum_length,
		},
		abuseReportPromptText = "PlayerFeedbacks.VoteForm.Message.ReportAbuseInsteadLong",
		reportFlowPageTitle = "PlayerFeedbacks.VoteForm.Message.Action.Report",
	})

	local flag = #selectedCategoryIds > 0 and text2 == nil
	if GetFFlagEdpPlayerFeedbackCommentsOnly() then
		flag = #selectedCategoryIds > 0 and getTextLength(text) > 0 and text2 == nil -- inferred equivalent call
		local state4, setState4 = useState(false)
		useEffect(function()
			task.defer(function()
				if not state4 and ref2.current then
					setState4(true)
					ref2.current:CaptureFocus()
				end
			end)
		end, { ref2, state4 })
	end

	local callback = React.useCallback(function()
		dispatch(props.closeCentralOverlayThunk())
	end, { props.closeCentralOverlayThunk })

	local onCloseClicked = React.useCallback(function()
		PlayerFeedbackEvents.DismissPlayerFeedbackFormModal(roactService2, rootPlaceId, { categoryType = categoryType })
		callback()
	end, { callback, categoryType, rootPlaceId, roactService2 })

	local onOptionSelected = React.useCallback(function(p)
		PlayerFeedbackEvents.TogglePlayerFeedbackFormModalReason(roactService2, rootPlaceId, {
			categoryType = categoryType,
		})
		setSelectedCategoryIds(p)
	end, {})

	local onActivated = React.useCallback(
		function()
			PlayerFeedbackEvents.ClickPlayerFeedbackFormModalSubmit(roactService2, rootPlaceId, {
				categoryType = categoryType,
			})

			if #selectedCategoryIds == 0 then
				return
			end

			if GetFFlagEdpPlayerFeedbackCommentsOnly() and getTextLength(text) == 0 then -- inferred equivalent call
				PlayerFeedbackEvents.SubmitPlayerFeedbackFailCommentValidation(roactService2, rootPlaceId, {
					categoryType = categoryType,
					value = "CommentTooShort",
				})
				setText2(localization.commentTooShortMessage)
				return
			end

			if getTextLength(text) > 0 and getTextLength(text) < comment.minimum_length then -- inferred equivalent call
				PlayerFeedbackEvents.SubmitPlayerFeedbackFailCommentValidation(roactService2, rootPlaceId, {
					categoryType = categoryType,
					value = "CommentTooShort",
				})
				setText2(localization.commentTooShortMessage)
				return
			end
			if getTextLength(text) > comment.maximum_length then -- inferred equivalent call
				PlayerFeedbackEvents.SubmitPlayerFeedbackFailCommentValidation(roactService2, rootPlaceId, {
					categoryType = categoryType,
					value = "CommentTooLong",
				})
				setText2(localization.commentTooLongMessage)
				return
			end

			dispatch(
				SubmitGamePlayerFeedback.Post(roactService, rootPlaceId, categoryType, selectedCategoryIds, text)
			):andThen(function(_)
				dispatch(SetCurrentToastMessage({ toastMessage = "PlayerFeedbacks.VoteForm.Message.SubmitSuccess" }))
				if props.onSubmitted then
					props.onSubmitted()
				end
				callback()
			end, function(networkingErrorToast)
				dispatch(setNetworkingErrorToast(networkingErrorToast))
			end)
		end,
		{
			roactService,
			roactService2,
			comment.maximum_length,
			comment.minimum_length,
			localization.commentTooShortMessage,
			localization.commentTooLongMessage,
			rootPlaceId,
			categoryType,
			selectedCategoryIds,
			text,
			props.onSubmitted,
			callback,
		}
	)

	useEffect(function()
		PlayerFeedbackEvents.PlayerFeedbackFormModalMounted(roactService2, rootPlaceId, { categoryType = categoryType })
	end, { roactService2, rootPlaceId, categoryType })

	local callback2 = React.useCallback(function()
		PlayerFeedbackEvents.FocusPlayerFeedbackFormModalComment(roactService2, rootPlaceId, {
			categoryType = categoryType,
		})
	end, { roactService2, rootPlaceId, categoryType })

	local callback3 = React.useCallback(function()
		PlayerFeedbackEvents.ClickPlayerFeedbackFormAbuseReportPrompt(roactService2, rootPlaceId, {
			categoryType = categoryType,
		})
		dispatch(OpenDynamicAbuseReport({
			abuseVector = AbuseVector.Place,
			targetId = rootPlaceId,
			custom =
				if FFlagAddThumbnailSelectorReport and defineFastFlag2 then {
					universeId = props.universeId,
				} else nil,

			onClose = function()
				dispatch(closeCentralOverlay())
			end,
		}))
	end, { roactService2, rootPlaceId, categoryType, rootPlaceId })

	local callback4 = React.useCallback(function()
		PlayerFeedbackEvents.ClickPlayerFeedbackFormAbuseReportPrompt(roactService2, rootPlaceId, {
			categoryType = categoryType,
		})
		local v = {
			name = AppPage.GenericWebPage,
			detail = UrlBuilder.game.report({ placeId = rootPlaceId }),
			extraProps = { title = localization.reportFlowPageTitle },
		}
		if FFlagSignalsNavP3Dispatch then
			navigationCommands.down(navigationCommands.fromLegacyPage(v))
		else
			dispatch(navigateDown(v))
		end
		callback()
	end, { roactService2, rootPlaceId, categoryType, callback })
	local callback5 = React.useCallback(function()
		PlayerFeedbackEvents.ClickPlayerFeedbackFormModalDisclaimer(roactService2, rootPlaceId, {
			categoryType = categoryType,
		})
		local v = {
			name = AppPage.GenericWebPage,
			detail = UrlBuilder.static.about.terms(),
		}
		if FFlagSignalsNavP3Dispatch then
			navigationCommands.down(navigationCommands.fromLegacyPage(v))
		else
			dispatch(navigateDown(v))
		end
		callback()
	end, { roactService2, rootPlaceId, categoryType, callback })

	local callback6 = React.useCallback(function(guiObject)
		local text = guiObject.Text
		setText(text)
		local textLength = getTextLength(text) -- inferred equivalent call
		local flag = textLength == 0 or textLength >= comment.minimum_length and textLength <= comment.maximum_length
		if text2 and flag then
			setText2(nil)
		end
	end, { text2, comment.minimum_length, comment.maximum_length })

	useEffect(function()
		if not ref or not ref.current or state2 == 0 then
			return
		end

		ref.current.CanvasPosition = Vector2.new(0, ref.current.AbsoluteCanvasSize.Y)
	end, { ref, state2 })

	useEffect(function()
		local onScreenKeyboardVisibleChangedConnection = UserInputService:GetPropertyChangedSignal("OnScreenKeyboardVisible")
			:Connect(function()
				setState(UserInputService.OnScreenKeyboardVisible)
				setState2(
					UserInputService.OnScreenKeyboardVisible and UserInputService.OnScreenKeyboardSize.Y or 0
				)
			end)

		return function()
			if onScreenKeyboardVisibleChangedConnection then
				onScreenKeyboardVisibleChangedConnection:Disconnect()
			end
			onScreenKeyboardVisibleChangedConnection = nil
		end
	end, {})

	return React.createElement(PartialPageModal, {
		title = metadata.form_title_label,
		screenSize = screenSize,
		onCloseClicked = onCloseClicked,
		position = state and UDim2.new(0.5, 0, 1, yOffset) or nil,
		anchorPoint = state and Vector2.new(0.5, 1) or nil,
		marginSize = 0,
	}, {
		Content = React.createElement(VerticalScrollView, {
			size = UDim2.new(
				1,
				0,
				0,
				math.min(state3 + 25, y)
			),
			useAutomaticCanvasSize = true,
			canvasSizeY = UDim.new(),
			elasticBehavior = Enum.ElasticBehavior.Never,
			scrollingFrameRef = ref,
			ref = ref,
		}, {
			UIListLayout = React.createElement("UIListLayout", {
				FillDirection = Enum.FillDirection.Vertical,
				SortOrder = Enum.SortOrder.LayoutOrder,
				HorizontalAlignment = Enum.HorizontalAlignment.Left,
				Padding = UDim.new(0, 16),
				[React.Change.AbsoluteContentSize] = function(p)
					setState3(p.AbsoluteContentSize.Y)
				end,
			}),
			ContentPadding = React.createElement("UIPadding", {
				PaddingTop = UDim.new(0, 24),
				PaddingLeft = UDim.new(0, 24),
				PaddingRight = UDim.new(0, 24),
			}),
			CheckboxesLabel = React.createElement("TextLabel", {
				BackgroundTransparency = 1,
				Text = category.label,
				TextSize = style.Font.BaseSize,
				TextColor3 = tokens.Color.Content.Emphasis.Color3,
				TextTransparency = tokens.Color.Content.Emphasis.Transparency,
				FontFace = normalizeFontFace(tokens.Typography.TitleLarge.Font),
				TextXAlignment = Enum.TextXAlignment.Left,
				AutomaticSize = Enum.AutomaticSize.Y,
				TextWrapped = true,
				Size = UDim2.new(1, 0, 0, 0),
				LayoutOrder = 0,
			}),
			CategoryCheckboxes = if GetFFlagEdpPlayerFeedbackCommentsOnly()
				then nil
				else React.createElement(CategoryCheckboxes, {
					category = category,
					selectedCategoryIds = selectedCategoryIds,
					onOptionSelected = onOptionSelected,
					layoutOrder = 1,
				}),
			CommmentLabel = if GetFFlagEdpPlayerFeedbackCommentsOnly()
				then nil
				else v3 and React.createElement("TextLabel", {
					BackgroundTransparency = 1,
					Text = comment.label,
					TextSize = style.Font.BaseSize,
					TextColor3 = tokens.Color.Content.Emphasis.Color3,
					TextTransparency = tokens.Color.Content.Emphasis.Transparency,
					FontFace = normalizeFontFace(tokens.Typography.TitleLarge.Font),
					TextXAlignment = Enum.TextXAlignment.Left,
					AutomaticSize = Enum.AutomaticSize.Y,
					TextWrapped = true,
					Size = UDim2.new(1, 0, 0, 0),
					LayoutOrder = 2,
				}),
			Commment = v3 and React.createElement("Frame", {
				BorderSizePixel = 1,
				BackgroundColor3 = tokens.Color.Surface.Surface_200.Color3,
				BackgroundTransparency = tokens.Color.Surface.Surface_200.Transparency,
				AutomaticSize = Enum.AutomaticSize.Y,
				LayoutOrder = 3,
				Size = UDim2.new(1, 0, 0, 0),
			}, {
				UICorner = React.createElement("UICorner", {
					CornerRadius = UDim.new(0, tokens.Radius.Small),
				}),
				UIPadding = React.createElement("UIPadding", {
					PaddingTop = UDim.new(0, 8),
					PaddingBottom = UDim.new(0, 8),
					PaddingLeft = UDim.new(0, 8),
					PaddingRight = UDim.new(0, 8),
				}),
				TextBox = React.createElement("TextBox", {
					Text = text,
					PlaceholderText = comment.placeholder_text,
					PlaceholderColor3 = style.Theme.TextMuted.Color,
					Size = UDim2.new(1, 0, 0, 100),
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Top,
					ClearTextOnFocus = false,
					MultiLine = true,
					TextWrapped = true,
					ClipsDescendants = true,
					OverlayNativeInput = true,
					TextColor3 = tokens.Color.Content.Emphasis.Color3,
					TextTransparency = tokens.Color.Content.Emphasis.Transparency,
					BackgroundColor3 = tokens.Color.Surface.Surface_200.Color3,
					BackgroundTransparency = tokens.Color.Surface.Surface_200.Transparency,
					FontFace = normalizeFontFace(tokens.Typography.BodyLarge.Font),
					TextSize = tokens.Typography.BodyLarge.FontSize,
					AutomaticSize = Enum.AutomaticSize.Y,
					BorderSizePixel = 0,
					ref = ref2,
					[React.Change.Text] = callback6,
					[React.Event.Focused] = callback2,
				}),
			}),
			HelperText = if v3 and text2 ~= nil
				then React.createElement("TextLabel", {
					Text = text2,
					TextXAlignment = Enum.TextXAlignment.Left,
					TextYAlignment = Enum.TextYAlignment.Top,
					TextWrapped = true,
					BackgroundTransparency = 1,
					TextColor3 = style.Theme.Alert.Color,
					FontFace = normalizeFontFace(tokens.Typography.CaptionSmall.Font),
					TextSize = tokens.Typography.CaptionLarge.FontSize,
					LineHeight = tokens.Typography.CaptionSmall.LineHeight,
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					LayoutOrder = 4,
				})
				else nil,

			Buttons = React.createElement("Frame", {
				BackgroundTransparency = 1,
				AutomaticSize = Enum.AutomaticSize.Y,
				LayoutOrder = 5,
				Size = UDim2.new(1, 0, 0, 0),
			}, {
				ButtonStack = React.createElement(ButtonStack, {
					buttons = {
						{
							buttonType = ButtonType.PrimaryContextual,
							props = {
								onActivated = onActivated,
								isDisabled = flag == false,
								text = metadata.submit_button_label,
							},
						},
					},
				}),
			}),
			DisclaimerText = React.createElement("TextButton", {
				BackgroundTransparency = 1,
				AutomaticSize = Enum.AutomaticSize.Y,
				Size = UDim2.new(1, 0, 0, 0),
				FontFace = normalizeFontFace(tokens.Typography.CaptionLarge.Font),
				TextXAlignment = Enum.TextXAlignment.Left,
				TextWrapped = true,
				Text = metadata.disclaimer_label,
				[React.Event.Activated] = callback5,
				RichText = true,
				TextSize = tokens.Typography.CaptionLarge.FontSize,
				TextColor3 = style.Theme.TextMuted.Color,
				TextTransparency = style.Theme.TextMuted.Transparency,
				LineHeight = tokens.LineHeight.LineHeight_140,
				LayoutOrder = 6,
			}),
			AbuseReportPromptText = categoryType == "Downvote" and React.createElement("TextButton", {
				BackgroundTransparency = 1,
				AutomaticSize = Enum.AutomaticSize.XY,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextWrapped = true,
				Text = localization.abuseReportPromptText,
				[React.Event.Activated] =
					if FFlagEnableAbuseReportRevampFlow and defineFastFlag then callback3 else callback4,

				RichText = true,
				TextSize = tokens.Typography.CaptionLarge.FontSize,
				TextColor3 = style.Theme.TextMuted.Color,
				TextTransparency = style.Theme.TextMuted.Transparency,
				FontFace = normalizeFontFace(tokens.Typography.BodyLarge.Font),
				LineHeight = tokens.LineHeight.LineHeight_140,
				LayoutOrder = 7,
			}),
		}),
	})
end

return GamePlayerFeedbackFormModal