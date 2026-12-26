local Package = script.Parent.Parent.Parent
local parent = Package.Parent
local dependencies = require(Package.dependencies)
local TextKeys = require(Package.Common.TextKeys)
local Analytics = require(Package.Analytics)
local EventNames = Analytics.EventNames
local useAnalytics = Analytics.useAnalytics

local React = dependencies.React
local UIBlox = dependencies.UIBlox
local Foundation = dependencies.Foundation
local Radius = Foundation.Enums.Radius
local Skeleton = Foundation.Skeleton

local RoactFitComponents = dependencies.RoactFitComponents
local useLocalization = dependencies.Hooks.useLocalization
local SocialLibraries = dependencies.SocialLibraries
local RoactUtils = require(parent.RoactUtils)

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local FocusRoot = FocusNavigationUtils.FocusRoot
local FocusNavigableSurfaceIdentifierEnum = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum
local InputHandlers = require(parent.InputHandlers)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)

local FitFrameVertical = RoactFitComponents.FitFrameVertical
local FitTextLabel = RoactFitComponents.FitTextLabel
local InteractiveAlert = UIBlox.App.Dialog.Alert.InteractiveAlert
local ButtonType = UIBlox.App.Button.Enum.ButtonType
local useStyle = UIBlox.Core.Style.useStyle
local ImageSetLabel = UIBlox.Core.ImageSet.ImageSetLabel
local Images = UIBlox.App.ImageSet.Images
local IconSize = UIBlox.App.Constant.IconSize
local useEffectOnce = RoactUtils.Hooks.useEffectOnce

local CallbackInputBox = SocialLibraries.Components.CallbackInputBox

local FFlagSetAliasFixFocusNavigation = require(Package.Flags.FFlagSetAliasFixFocusNavigation)

local function SetAliasModal(props)
	local ref = React.useRef(nil)
	local state, setState = React.useState(Vector2.new(0, 0))
	local state2, setState2 = React.useState(props.alias)
	local v = props.alias and utf8.len(props.alias) or 0
	local state3, setState3 = React.useState(v)

	useEffectOnce(function()
		setState2(props.alias)
		setState3(v)
	end, props.isLoading == false)

	local style = useStyle()
	local font = style.Font
	local theme = style.Theme
	local inputTextSize = font.BaseSize * font.Body.RelativeSize
	local localization = useLocalization({
		titleText = TextKeys.CUSTOMIZE_NAME_MODAL_TITLE,
		cancelButtonText = TextKeys.CANCEL_BUTTON,
		saveButtonText = TextKeys.SAVE_BUTTON,
		descriptionText = if props.displayName
			then {
				TextKeys.SET_CUSTOM_NAME_DESCRIPTION,
				displayName = props.displayName,
			}
			else TextKeys.SET_CUSTOM_NAME_NO_DISPLAY_NAME_DESCRIPTION,
		recognizeFriendsByCustomNameText = TextKeys.RECOGNIZE_FRIENDS_BY_CUSTOM_NAME_DESCRIPTION,
		customNamePlaceholderText = TextKeys.CUSTOM_NAME_PLACEHOLDER,
		invalidAliasErrorText = TextKeys.INVALID_ALIAS_ERROR,
	})
	local analytics = useAnalytics()
	local ref2 = React.useRef(false)

	local flag = not props.hasSaveAliasError

	local callback = React.useCallback(function(guiObject)
		if state.X ~= guiObject.AbsoluteSize.X then
			setState(guiObject.AbsoluteSize)
		end
	end, { state })

	local function onActivated()
		props.saveOnActivated(state2)
	end

	local function onActivated2() -- 1 equivalent call inferred from this helper
		if analytics then
			analytics.fireAnalyticsEvent(EventNames.CustomizeNameModalClosed)
		end
		props.cancelOnActivated()
	end

	local function textChangedCallback(text: string)
		local result = utf8.len(text)
		if result == nil then
			return
		end

		local v = result
		if v > 20 then
			text = if state3 == 20 then state2 else string.sub(text, 1, utf8.offset(text, 21) - 1)

			v = 20
			if ref and ref.current then
				ref.current.Text = text
			end
		end
		setState3(v)
		setState2(text)

		if props.onTextChanged then
			props.onTextChanged()
		end

		if v == 0 and analytics then
			analytics.fireAnalyticsEvent(EventNames.CustomizeNameClearedInput)
		end

		if v == 20 and analytics and not ref2.current then
			ref2.current = true
			analytics.fireAnalyticsEvent(EventNames.CustomizeNameMaximumCharLimitTyped, {
				alias = text,
			})
		end
	end

	local eventHandlers = if FFlagSetAliasFixFocusNavigation
		then React.useMemo(function()
			local byNavigateBack = {}
			byNavigateBack[FocusNavigationEventNameEnum.NavigateBack] = {
				handler = InputHandlers.onRelease(function(object)
					onActivated2() -- inferred equivalent call
					object:cancel()
				end),
			}
			return byNavigateBack
		end, { onActivated2 })
		else nil

	local alert = React.createElement(InteractiveAlert, {
		title = localization.titleText,
		screenSize = props.screenSize,
		anchorPoint = Vector2.new(0.5, 0),
		position = UDim2.new(0.5, 0, 0, state.Y),
		middleContent = function()
			return React.createElement(FitFrameVertical, {
				BackgroundTransparency = 1,
				width = UDim.new(1, 0),
				FillDirection = Enum.FillDirection.Vertical,
				VerticalAlignment = Enum.VerticalAlignment.Center,
				contentPadding = UDim.new(0, 16),
				[React.Change.AbsoluteSize] = callback,
			}, {
				InputGroup = React.createElement("Frame", {
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					LayoutOrder = 1,
				}, {
					UIListLayout = React.createElement("UIListLayout", {
						FillDirection = Enum.FillDirection.Vertical,
						VerticalAlignment = Enum.VerticalAlignment.Center,
						HorizontalAlignment = Enum.HorizontalAlignment.Center,
						SortOrder = Enum.SortOrder.LayoutOrder,
					}),
					Description = React.createElement(FitTextLabel, {
						LayoutOrder = 1,
						BackgroundTransparency = 1,
						TextWrapped = true,
						width = FitTextLabel.Width.FitToText,
						maximumWidth = state.X,
						Font = font.Body.Font,
						Text = localization.descriptionText,
						TextSize = font.BaseSize * font.Body.RelativeSize,
						TextColor3 = theme.TextDefault.Color,
						RichText = true,
					}),
					RecognizeFriendsByCustomNameContainer = React.createElement("Frame", {
						BackgroundTransparency = 1,
						Size = UDim2.fromScale(1, 0),
						AutomaticSize = Enum.AutomaticSize.Y,
						LayoutOrder = 2,
					}, {
						UIPadding = React.createElement("UIPadding", {
							PaddingTop = UDim.new(0, 2),
							PaddingBottom = UDim.new(0, 24),
						}),
						RecognizeFriendsByCustomName = React.createElement(FitTextLabel, {
							LayoutOrder = 1,
							BackgroundTransparency = 1,
							TextWrapped = true,
							width = FitTextLabel.Width.FitToText,
							maximumWidth = state.X,
							Font = font.CaptionBody.Font,
							Text = localization.recognizeFriendsByCustomNameText,
							TextSize = font.BaseSize * font.CaptionBody.RelativeSize,
							TextColor3 = theme.TextDefault.Color,
						}),
					}),
					LoadingShimmer = if props.isLoading
						then React.createElement(Skeleton, {
							Size = UDim2.new(1, 0, 0, inputTextSize + 20),
							LayoutOrder = 3,
							radius = Radius.Medium,
						})
						else nil,

					InputBackground = if not props.isLoading
						then React.createElement(ImageSetLabel, {
							Size = UDim2.new(1, 0, 0, inputTextSize + 20),
							BackgroundTransparency = 1,
							LayoutOrder = 3,
							Image = Images["component_assets/circle_21"],
							ImageColor3 = theme.UIMuted.Color,
							ImageTransparency = theme.UIMuted.Transparency,
							ScaleType = Enum.ScaleType.Slice,
							SliceCenter = Rect.new(8, 8, 9, 9),
						}, {
							InputBorder = React.createElement(ImageSetLabel, {
								Size = UDim2.new(1, 0, 0, inputTextSize + 20),
								BackgroundTransparency = 1,
								LayoutOrder = 1,
								Image = Images["component_assets/circle_21_stroke_1"],
								ImageColor3 = if props.hasSaveAliasError then theme.Alert.Color else theme.Divider.Color,
								ScaleType = Enum.ScaleType.Slice,
								SliceCenter = Rect.new(8, 8, 9, 9),
							}, {
								Padding = React.createElement("UIPadding", {
									PaddingLeft = UDim.new(0, 12),
									PaddingRight = UDim.new(0, 12),
								}),
								Textbox = React.createElement(CallbackInputBox, {
									inputTextXAlignment = Enum.TextXAlignment.Left,
									inputTextColor3 = theme.TextDefault.Color,
									inputTextTransparency = theme.TextDefault.Transparency,
									inputTextSize = inputTextSize,
									initialInputText = props.alias,
									placeholderText = localization.customNamePlaceholderText,
									placeholderTextColor3 = theme.TextDefault.Color,
									captureFocusOnMount = true,
									clearIcon = Images["icons/actions/edit/clear_small"],
									clearIconColor3 = theme.IconEmphasis.Color,
									clearIconTransparency = theme.IconEmphasis.Transparency,
									clearButtonSize = IconSize.Small,
									clearButtonDisabled = false,
									textChangedCallback = textChangedCallback,
									inputBoxRef = ref,
								}),
							}),
						})
						else nil,
				}),

				Counter = React.createElement("Frame", {
					BackgroundTransparency = 1,
					Size = UDim2.fromScale(1, 0),
					AutomaticSize = Enum.AutomaticSize.Y,
					LayoutOrder = 2,
				}, {
					React.createElement(FitTextLabel, {
						BackgroundTransparency = 1,
						width = FitTextLabel.Width.FitToText,
						maximumWidth = state.X,
						Font = font.CaptionBody.Font,
						Text = if props.hasSaveAliasError
							then localization.invalidAliasErrorText
							else string.format("%d/%d", state3, 20),
						TextSize = font.BaseSize * font.CaptionBody.RelativeSize,
						TextColor3 =
							if state3 == 20 or props.hasSaveAliasError then theme.Alert.Color else theme.TextMuted.Color,
						TextTransparency = if state3 == 20 or props.hasSaveAliasError
							then theme.Alert.Transparency
							else theme.TextMuted.Transparency,
						AnchorPoint = if props.hasSaveAliasError then Vector2.new(0, 0.5) else Vector2.new(1, 0.5),
						Position = if props.hasSaveAliasError then nil else UDim2.fromScale(1, 0),
					}, {
						UISizeConstraint = React.createElement("UISizeConstraint", {
							MaxSize = Vector2.new(math.huge, font.BaseSize * font.CaptionBody.RelativeSize * 2),
						}),
					}),
				}),
			})
		end,
		buttonStackInfo = {
			buttons = {
				{
					buttonType = ButtonType.Secondary,
					props = {
						onActivated = onActivated2,
						text = localization.cancelButtonText,
					},
				},
				{
					buttonType = ButtonType.PrimarySystem,
					props = {
						onActivated = onActivated,
						text = localization.saveButtonText,
						isDisabled = not flag,
					},
				},
			},
			buttonHeight = 48,
			marginBetween = 6,
			forcedFillDirection = Enum.FillDirection.Horizontal,
		},
	})

	if FFlagSetAliasFixFocusNavigation then
		return React.createElement(FocusRoot, {
			surfaceIdentifier = FocusNavigableSurfaceIdentifierEnum.PopUp,
			isAutoFocusRoot = true,
			isIsolated = true,
			eventHandlers = eventHandlers,
		}, { Alert = alert })
	end

	return alert
end

return SetAliasModal