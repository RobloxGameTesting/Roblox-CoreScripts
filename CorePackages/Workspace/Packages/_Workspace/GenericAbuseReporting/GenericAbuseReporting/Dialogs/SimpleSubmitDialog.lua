local GenericAbuseReporting = script:FindFirstAncestor("GenericAbuseReporting")
local parent = GenericAbuseReporting.Parent

local DsaIllegalContentReporting = require(parent.DsaIllegalContentReporting)
local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)
local SharedFlags = require(parent.SharedFlags)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local useLocalizedStrings = require(GenericAbuseReporting.LocalizationKeys.useLocalizedStrings)
local CommentTextField = require(GenericAbuseReporting.Common.CommentTextField)
local Frame = require(GenericAbuseReporting.Common.Frame)
local UIListLayout = require(GenericAbuseReporting.Common.UIListLayout)
local ReasonDropdown = require(GenericAbuseReporting.Common.ReasonDropdown)
local MODAL_POSITION_OFFSET = require(GenericAbuseReporting.Common.MODAL_POSITION_OFFSET)
local getModalPlacement = require(GenericAbuseReporting.Common.getModalPlacement)
local useOnScreenKeyboardHeight = require(GenericAbuseReporting.Common.useOnScreenKeyboardHeight)
local FFlagAbuseReportCenteredDialogs = require(GenericAbuseReporting.Flags.FFlagAbuseReportCenteredDialogs)

local PartialPageModal = UIBlox.App.Dialog.Modal.PartialPageModal
local CloseButtonIcon = UIBlox.App.Dialog.Enum.CloseButtonIcon
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local StyledTextLabel = UIBlox.App.Text.StyledTextLabel
local useLayerCollector = UIBlox.Core.Layout.LayerCollector.useLayerCollector
local useTokens = Foundation.Hooks.useTokens
local View = Foundation.View
local ScrollView = Foundation.ScrollView
local ScrollBarVisibility = Foundation.Enums.ScrollBarVisibility
local Text = Foundation.Text

local GenericReportLink = DsaIllegalContentReporting.GenericReportLink
local showGenericIllegalContentReportingLink = DsaIllegalContentReporting.isShowGenericIllegalContentReportingLink()
local TakeItDownReportLink = DsaIllegalContentReporting.TakeItDownReportLink
local getTakeItDownReportLinkVisibility = DsaIllegalContentReporting.getTakeItDownReportLinkVisibility

local useAnalyticsDispatch = require(GenericAbuseReporting.Analytics.useAnalyticsDispatch)
local OnFormCommentUpdated = require(GenericAbuseReporting.Analytics.Actions.OnFormCommentUpdated)
local OnFormReasonSelected = require(GenericAbuseReporting.Analytics.Actions.OnFormReasonSelected)

local createNextOrder = require(parent.ReactUtils).createNextOrder
local FFlagAddAbuseReportOffsetForLandscape = SharedFlags.FFlagAddAbuseReportOffsetForLandscape
local FFlagAddTakeItDownReportLinkToSurfaces = SharedFlags.FFlagAddTakeItDownReportLinkToSurfaces

local function getScreenSizeOffset(absoluteSize: Vector2): number -- 1 equivalent call inferred from this helper
	if FFlagAddAbuseReportOffsetForLandscape then
		return if absoluteSize.X > absoluteSize.Y then 180 else 100
	end
	return 100
end

local function getContentRightPadding(state: Vector2, state2: Vector2): number -- 1 equivalent call inferred from this helper
	return if state.Y > state2.Y then 16 else 1
end

local function SubmitDialog(props)
	local analyticsDispatch = useAnalyticsDispatch()
	local focusGuiObject = ReactFocusNavigation.useFocusGuiObject()
	local lastInputMode = FocusNavigationUtils.useLastInputMode()
	local tokens = useTokens()
	local isDropdownError, setIsDropdownError = React.useState(false)
	local state, setState = React.useState("")
	local text, setText = React.useState("")
	local text2, setText2 = React.useState("")
	local ref = React.useRef(nil)
	local state2, setState2 = React.useState(Vector2.zero)
	local state3, setState3 = React.useState(Vector2.zero)
	local state4, setState4 = React.useState(0)
	local state5, setState5 = React.useState(0)
	local ref2 = React.useRef(nil)
	local state6, setState6 = React.useState(0)
	local ref3 = React.useRef(nil)
	local state7, setState7 = React.useState(0)
	local maxHeight, setMaxHeight = React.useState(96)

	local layerCollector = useLayerCollector()
	local absoluteSize = layerCollector.absoluteSize

	local isKeyboardShowing
	if FFlagAbuseReportCenteredDialogs then
		isKeyboardShowing = useOnScreenKeyboardHeight(props.isCentered == true).isKeyboardShowing
	else
		isKeyboardShowing = false
	end

	React.useEffect(function()
		setMaxHeight(
			math.max(
				96,
				state2.Y - (state6 - state5) - state4 - 20
			)
		)
	end, { state2.Y, state6, state5, state4 })

	React.useEffect(function()
		if ref2.current then
			setState4(ref2.current.AbsoluteSize.Y)
			setState6(ref2.current.AbsolutePosition.Y)
		end
	end, { ref2.current, absoluteSize })

	React.useEffect(function()
		if ref.current then
			local scrollingFrame = ref.current:FindFirstChildWhichIsA("ScrollingFrame")
			if scrollingFrame then
				scrollingFrame:GetPropertyChangedSignal("AbsoluteWindowSize"):Connect(function()
					setState3(scrollingFrame.AbsoluteWindowSize)
					setState2(scrollingFrame.AbsoluteCanvasSize)
				end)
				scrollingFrame.Selectable = false
			end
			setState5(ref.current.AbsolutePosition.Y)
		else
			setState2(Vector2.zero)
		end
	end, { ref.current, absoluteSize })

	React.useEffect(function()
		if ref3.current then
			setState7(ref3.current.AbsoluteContentSize.Y)
		end
	end, { ref3.current })

	local onActivated = React.useCallback(function()
		if state ~= "" then
			props.onSubmit(state, text2)
		elseif props.reportCategoryDefaultKey ~= nil then
			props.onSubmit(props.reportCategoryDefaultKey, text2)
		else
			setIsDropdownError(true)
		end
	end, { props.onSubmit, state, text2, setIsDropdownError })

	local onSelectedAbuseType = React.useCallback(function(reason_selection)
		setState(reason_selection)
		analyticsDispatch(OnFormReasonSelected({ reason_selection = reason_selection }))
		if lastInputMode == "Focus" and ref2.current then
			local spawnButton = ref2.current:FindFirstChild("SpawnButton", true)
			if spawnButton and spawnButton:IsA("GuiObject") then
				focusGuiObject(spawnButton)
			end
		end
	end, { analyticsDispatch, focusGuiObject, lastInputMode })

	local onUpdate = React.useCallback(function(p: string)
		setText2(p)
		analyticsDispatch(OnFormCommentUpdated({
			comment_added = #p > 0,
		}))
	end, { analyticsDispatch })

	local v
	if props.localizationKeys then
		v = useLocalization(props.localizationKeys)
	else
		v = useLocalizedStrings()
	end

	local localization = useLocalization({
		submitDialogReasonSubheading = "Feature.ReportAbuse.Label.WhatWasWrong",
		selectOnePrompt = "Feature.ReportAbuse.Label.PleaseSelectOne",
		submitDialogCommentSubheading = "Feature.ReportAbuse.Label.TellUsWhatHappened",
		submitDialogTextBoxPlaceholder = "Feature.SettingsHub.Label.ReportComment",
		defaultKey = props.reportCategories[1].localizationKey,
	})

	local nextOrder = createNextOrder()

	local element = React.createElement(ReasonDropdown, {
		options = props.reportCategories,
		screenSize = absoluteSize,
		maxHeight = maxHeight,
		menuItemHeight = 48,
		isDropdownError = isDropdownError,
		setDropdownError = setIsDropdownError,
		onSelectedAbuseType = onSelectedAbuseType,
		reportCategoryDefaultKey = props.reportCategoryDefaultKey,
		setDescription = setText,
		isDisabled = props.isDisabled,
	})

	local element2 = React.createElement("Frame", {
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
		LayoutOrder = nextOrder(),
	}, {
		Layout = React.createElement(UIListLayout, {
			Padding = UDim.new(0, 7),
			FillDirection = Enum.FillDirection.Vertical,
			HorizontalAlignment = Enum.HorizontalAlignment.Left,
		}),
		Padding = React.createElement("UIPadding", { PaddingBottom = UDim.new(0, 15) }),
		TextFrame = React.createElement(View, {
			Size = UDim2.new(1, 0, 0, 48),
			tag = "radius-medium stroke-standard stroke-system-neutral padding-left-small",
		}, {
			Text = React.createElement(Text, {
				Text = localization.defaultKey,
				TextXAlignment = Enum.TextXAlignment.Left,
				tag = "size-full content-muted",
			}),
		}),
	})

	local result = React.useMemo(function()
		return function()
			return React.createElement(
				View,
				{ tag = "size-full-0 auto-y col padding-x-xlarge padding-top-small" },
				{
					GenericReportingLink = if showGenericIllegalContentReportingLink
						then React.createElement(GenericReportLink, { layoutOrder = 2 })
						else nil,
				}
			)
		end
	end, {})

	local result2
	if FFlagAddTakeItDownReportLinkToSurfaces then
		result2 = React.useMemo(function()
			return function()
				return React.createElement(
					View,
					{ tag = "col gap-medium size-full-0 auto-y padding-x-xlarge padding-top-small" },
					{
						GenericReportLink = if showGenericIllegalContentReportingLink
							then React.createElement(GenericReportLink)
							else nil,

						TakeItDownReportLink = if getTakeItDownReportLinkVisibility()
							then React.createElement(TakeItDownReportLink, { layoutOrder = 2 })
							else nil,
					}
				)
			end
		end, {})
	end

	local v2 = FFlagAddTakeItDownReportLinkToSurfaces
		and (showGenericIllegalContentReportingLink or getTakeItDownReportLinkVisibility())

	local modalPlacement
	if FFlagAbuseReportCenteredDialogs then
		modalPlacement = getModalPlacement(layerCollector.insets.top, props.isCentered and not isKeyboardShowing)
	end

	return React.createElement(PartialPageModal, {
		screenSize = Vector2.new(
			absoluteSize.X * (props.scaleDialog and props.scaleDialog.X or 1),
			(absoluteSize.Y - layerCollector.insets.top) * (props.scaleDialog and props.scaleDialog.Y or 1)
		),
		position = if FFlagAbuseReportCenteredDialogs
			then modalPlacement.position
			else UDim2.new(0.5, 0, 0, layerCollector.insets.top + MODAL_POSITION_OFFSET),
		anchorPoint = if FFlagAbuseReportCenteredDialogs then modalPlacement.anchorPoint else Vector2.new(0.5, 0),
		title = v.formTitle,
		onCloseClicked = props.onAbandon,
		buttonStackProps = {
			buttons = {
				{
					buttonType = ButtonType.PrimaryContextual,
					props = {
						onActivated = onActivated,
						text = v.formSubmit,
					},
				},
			},
		},
		footerContent = if FFlagAddTakeItDownReportLinkToSurfaces
			then props.footerContent or v2 and result2 or nil
			else props.footerContent or showGenericIllegalContentReportingLink and result or nil,

		closeButtonIcon = if props.useBackButton then CloseButtonIcon.Back else nil,
	}, {
		SubmitContainer = React.createElement("Frame", {
			BackgroundTransparency = 1,
			AutomaticSize = Enum.AutomaticSize.Y,
			Size = UDim2.fromScale(1, 0),
		}, {
			SubmitReportFrame = React.createElement(ScrollView, {
				Size = UDim2.new(
					1,
					0,
					0,
					math.min(
						absoluteSize.Y
							- layerCollector.insets.top
							- getScreenSizeOffset(absoluteSize) -- inferred equivalent call
							- (props.footerContent == nil and showGenericIllegalContentReportingLink and 25 or 0),
						state7 + 50 + 50
					)
				),

				scroll = {
					AutomaticCanvasSize = Enum.AutomaticSize.Y,
					CanvasSize = UDim2.fromOffset(0, 0),
					scrollBarVisibility = ScrollBarVisibility.Always,
					ScrollingDirection = Enum.ScrollingDirection.Y,
				},
				ref = ref,
			}, {
				Layout = React.createElement(UIListLayout, {
					Padding = UDim.new(0, 16),
					FillDirection = Enum.FillDirection.Vertical,
					HorizontalAlignment = Enum.HorizontalAlignment.Left,
					Ref = ref3,
				}),
				Padding = React.createElement("UIPadding", {
					PaddingTop = UDim.new(0, 16),
					PaddingBottom = UDim.new(0, 16),

					PaddingLeft = UDim.new(0, 1),

					PaddingRight = UDim.new(0, getContentRightPadding(state2, state3)), -- inferred equivalent call
				}),
				TopCustomComponent = props.topCustomComponent,
				ReportReasonFrame = React.createElement(Frame, {
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					ZIndex = 2,
					LayoutOrder = nextOrder(),
				}, {
					Layout = React.createElement(UIListLayout, {
						Padding = UDim.new(0, 14),
						FillDirection = Enum.FillDirection.Vertical,
						HorizontalAlignment = Enum.HorizontalAlignment.Left,
					}),
					ReportReasonSubheading = React.createElement(StyledTextLabel, {
						text = "1. " .. localization.submitDialogReasonSubheading,
						fontStyle = tokens.Typography.TitleLarge,
						colorStyle = tokens.Color.Content.Default,
						layoutOrder = nextOrder(),
						automaticSize = Enum.AutomaticSize.XY,
					}),
					DropdownPosition = React.createElement(Frame, {
						AutomaticSize = Enum.AutomaticSize.None,
						Size = UDim2.new(1, 0, 0, 48),
						ZIndex = 2,
						LayoutOrder = nextOrder(),
						ref = ref2,
					}, {
						ReportReasonPrompt = if props.isReportCategoryReadonly then element2 else element,
					}),

					ReportReasonSubtext = if isDropdownError then React.createElement(StyledTextLabel, {
							text = localization.selectOnePrompt,
							fontStyle = tokens.Typography.BodySmall,
							colorStyle = tokens.Color.System.Alert,
							layoutOrder = nextOrder(),
							automaticSize = Enum.AutomaticSize.XY,
						})
						elseif text ~= ""
						then React.createElement(StyledTextLabel, {
							text = text,
							fontStyle = tokens.Typography.BodySmall,
							colorStyle = tokens.Color.Content.Default,
							layoutOrder = nextOrder(),
							automaticSize = Enum.AutomaticSize.XY,
						})
						else nil,

					Padding = if text ~= "" or isDropdownError
						then React.createElement("UIPadding", { PaddingBottom = UDim.new(0, 10) })
						else nil,
				}),

				ReportCommentFrame = React.createElement(Frame, {
					Size = UDim2.new(1, 0, 0, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					LayoutOrder = nextOrder(),
				}, {
					Layout = React.createElement(UIListLayout, {
						Padding = UDim.new(0, 14),
						FillDirection = Enum.FillDirection.Vertical,
						HorizontalAlignment = Enum.HorizontalAlignment.Left,
					}),
					Padding = React.createElement("UIPadding", { PaddingBottom = UDim.new(0, 15) }),
					ReportCommentSubheading = React.createElement(StyledTextLabel, {
						text = "2. " .. localization.submitDialogCommentSubheading,
						fontStyle = tokens.Typography.TitleLarge,
						colorStyle = tokens.Color.Content.Default,
						layoutOrder = nextOrder(),
						automaticSize = Enum.AutomaticSize.XY,
					}),
					CommentTextField = React.createElement(CommentTextField, {
						layoutOrder = nextOrder(),
						text = text2,
						placeholderText = localization.submitDialogTextBoxPlaceholder,
						onUpdate = onUpdate,
					}),
				}),
			}),
		}),
	})
end

return SubmitDialog