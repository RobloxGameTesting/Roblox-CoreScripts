local AuthSignup = script:FindFirstAncestor("AuthSignup")
local parent = AuthSignup.Parent

local Roact = require(parent.Roact)
local React = require(parent.React)

local Otter = require(parent.Otter)
local UIBlox = require(parent.UIBlox)
local Foundation = require(parent.Foundation)
local IconSize = Foundation.Enums.IconSize
local Loading = Foundation.Loading

local OpenTypeSupport = UIBlox.Utility.OpenTypeSupport
local withStyle = UIBlox.Style.withStyle
local withLocalization = require(parent.Localization).withLocalization

local AuthCommon = require(parent.AuthCommon)
local formatBoldRichText = AuthCommon.Utils.formatBoldRichText
local FitChildren = AuthCommon.Components.FitChildren
local FitTextLabel = AuthCommon.Components.FitTextLabel
local AuthStatefulRoundCornerBorder = AuthCommon.Components.AuthStatefulRoundCornerBorder
local PasswordBox = AuthCommon.Components.PasswordBox
local GenericTextBox = AuthCommon.Components.GenericTextBox
local IssueTracker = AuthCommon.Components.IssueTracker

local InputValidity = AuthCommon.Enums.InputValidity
local RegisterAuditContent = AuthCommon.Components.RegisterAuditContent

local TextInput = Foundation.TextInput
local InputLabel = Foundation.InputLabel

local CollapsingTextInputValidator = Roact.PureComponent:extend("CollapsingTextInputValidator")

local SharedFlags = require(parent.SharedFlags)
local GetFFlagLuaAppEnable10ftSignUpView = SharedFlags.GetFFlagLuaAppEnable10ftSignUpView
local GetFFlagEnableAuthStatefulTextInputUpdates = SharedFlags.GetFFlagEnableAuthStatefulTextInputUpdates
local FFlagSignUpTrackFailedRequest = SharedFlags.FFlagSignUpTrackFailedRequest
local GetFFlagLuaAppEnableOpenTypeSupport = SharedFlags.GetFFlagLuaAppEnableOpenTypeSupport
local GetFFlagLuaAppEnableOpenTypeSignUpPageFix = SharedFlags.GetFFlagLuaAppEnableOpenTypeSignUpPageFix
local enableAndroidPasswordSuggestion = game:GetEngineFeature("EnableAndroidPasswordSuggestion")
local GetFFlagEnableAuditForSinglePageSignUp = SharedFlags.GetFFlagEnableAuditForSinglePageSignUp
local GetFFlagAuthCollapsingValidatorFoundationInput = SharedFlags.GetFFlagAuthCollapsingValidatorFoundationInput
local FFlagAuthValidatorStyleOverrides = SharedFlags.FFlagAuthValidatorStyleOverrides
local FFlagAuthValidatorRebindTextBoxRef = SharedFlags.FFlagAuthValidatorRebindTextBoxRef

local function computeIsInErrorState(p, data) -- 3 equivalent calls inferred from this helper
	if FFlagSignUpTrackFailedRequest and p.hasFieldFailed then
		return true
	end

	if not p.prerequisiteMet then
		return data.textBoxFocused or data.interactionBegan and data.inputTextToValidate ~= ""
	elseif data.inputTextToValidate == "" then
		return false
	elseif data.isInputTextValid == InputValidity.Invalid then
		return data.interactionBegan
	end
	return false
end

CollapsingTextInputValidator.defaultProps = {
	prerequisiteMet = true,
	captureFocusOnTapStart = true,
}

function CollapsingTextInputValidator:init()
	local props = self.props
	self.state = {
		inputTextToValidate = "",
		validatedInputText = "",
		isInputTextValid = InputValidity.Unvalidated,
		interactionBegan = false,
		textBoxFocused = false,
		textBoxHover = false,
		issueSummaryHeight = 0,
		issueFullListHeight = 0,
	}

	self.isMounted = false
	self.frameRef = Roact.createRef()

	if self:isUsingFoundationTextInput() then
		self.foundationTextBoxRef = Roact.createRef()
		self.foundationProxyText = props.prefilledText or ""
		self.foundationTextBoxProxy = nil
	end

	if FFlagAuthValidatorRebindTextBoxRef and self.foundationTextBoxRef == nil then
		self.foundationTextBoxRef = Roact.createRef()
	end

	function self.getFrameRef()
		local props = self.props
		return props.frameRef or self.frameRef
	end

	self.issueSummaryTextTransparency, self.updateIssueSummaryTextTransparency = Roact.createBinding(1)
	self.issueFullListTextTransparency, self.updateIssueFullListTextTransparency = Roact.createBinding(1)
	self.issueCheckmarkTransparency, self.updateIssueCheckmarkTransparency = Roact.createBinding(1)
	self.issueTrackerHeight, self.updateIssueTrackerHeight = Roact.createBinding(UDim2.new(1, 0, 0, 0))

	function self.getContentGap()
		local props = self.props
		if FFlagAuthValidatorStyleOverrides and props.contentGapOverride then
			return props.contentGapOverride
		end
		if GetFFlagLuaAppEnable10ftSignUpView() and props.tokens then
			return props.tokens.boxPadding
		end
		return 5
	end

	self.issueTrailingPadding = self.issueTrackerHeight:map(function(udim: UDim2)
		return UDim.new(0, -math.max(0, self.getContentGap() - udim.Y.Offset))
	end)

	self.springOptions = { frequency = 3 }

	function self.onSizeChange(key, guiObject)
		local absoluteSize = guiObject.AbsoluteSize

		if absoluteSize.X > 0 and absoluteSize.Y > 0 then
			spawn(function()
				if self.isMounted then
					self:setState({ [key] = absoluteSize.Y })
				end
			end)
		end
	end

	function self.onIssueSummarySizeChange(p)
		self.onSizeChange("issueSummaryHeight", p)
	end

	function self.onIssueFullListSizeChange(p)
		self.onSizeChange("issueFullListHeight", p)
	end

	function self.textInputChangedCallback(guiObject)
		spawn(function()
			local props = self.props
			if self.isMounted then
				local text = guiObject.Text
				local onInputTextChanged = props.onInputTextChanged

				if onInputTextChanged then
					onInputTextChanged(text, InputValidity.Unvalidated)
				end

				self:setState({
					inputTextToValidate = text,
					isInputTextValid = InputValidity.Unvalidated,
					interactionBegan = true,
				})
			end
		end)
	end

	function self.foundationTextInputChangedCallback(text)
		self.foundationProxyText = text
		self.textInputChangedCallback({ Text = text })
	end

	function self.bindFoundationTextBoxProxy()
		local props = self.props
		local textBoxRef = props.textBoxRef
		if textBoxRef == nil or self.foundationTextBoxProxy ~= nil then
			return
		end

		local functions = {
			CaptureFocus = function()
				local current = self.foundationTextBoxRef.current
				if current and current.focus then
					current.focus()
				end
			end,
			ReleaseFocus = function()
				local current = self.foundationTextBoxRef.current
				if current and current.releaseFocus then
					current.releaseFocus()
				end
			end,
			IsFocused = function(): boolean
				local current = self.foundationTextBoxRef.current
				if current and current.getIsFocused then
					return current.getIsFocused() == true
				end
				return false
			end,
		}

		self.foundationTextBoxProxy = functions
		textBoxRef.current = functions

		setmetatable(functions, {
			__index = function(_, key)
				if key == "Text" then
					return self.foundationProxyText or ""
				end
				return nil
			end,
			__newindex = function(_, key, value)
				if key == "Text" then
					local foundationProxyText = if typeof(value) == "string" then value else ""
					self.foundationProxyText = foundationProxyText
					self.foundationTextInputChangedCallback(foundationProxyText)
				else
					rawset(functions, key, value)
				end
			end,
		})
	end

	function self.onTextValidated(validatedInputText, isInputTextValid, p)
		spawn(function()
			local props = self.props
			if self.isMounted and self.state.inputTextToValidate == validatedInputText then
				local onInputTextValidated = props.onInputTextValidated

				if onInputTextValidated then
					if FFlagSignUpTrackFailedRequest then
						onInputTextValidated(validatedInputText, isInputTextValid, p)
					else
						onInputTextValidated(validatedInputText, isInputTextValid)
					end
				end

				self:setState({
					validatedInputText = validatedInputText,
					isInputTextValid = isInputTextValid,
				})
			end
		end)
	end

	function self.onTextInputBoxFocused()
		spawn(function()
			local props = self.props
			if self.isMounted then
				local frameRef = self.getFrameRef()
				if props.textBoxFocusedCallback and frameRef.current then
					props.textBoxFocusedCallback(frameRef.current.AbsolutePosition)
				end

				self:setState({ textBoxFocused = true })
			end
		end)
	end

	function self.onMouseEnter()
		if self.isMounted then
			self:setState({ textBoxHover = true })
		end
	end

	function self.onMouseLeave()
		if self.isMounted then
			self:setState({ textBoxHover = false })
		end
	end

	function self.onTextInputBoxFocusLost()
		spawn(function()
			local props = self.props
			if self.isMounted then
				if props.textBoxFocusLostCallback then
					props.textBoxFocusLostCallback()
				end

				self:setState({ textBoxFocused = false })
			end
		end)
	end

	function self.onPositionChanged()
		spawn(function()
			local props = self.props
			if self.isMounted and self.state.textBoxFocused then
				local frameRef = self.getFrameRef()
				if props.focusedTextBoxPositionChangedCallback and frameRef.current then
					props.focusedTextBoxPositionChangedCallback(frameRef.current.AbsolutePosition)
				end
			end
		end)
	end

	function self.isInErrorState()
		return computeIsInErrorState(self.props, self.state) -- inferred equivalent call
	end

	function self.textInputBoxWithBorder()
		return withStyle(function(p)
			local props = self.props
			local tokens = props.tokens
			local font = p.Font.Body.Font
			local textSize = p.Font.BaseSize * p.Font.Body.RelativeSize
			if GetFFlagLuaAppEnable10ftSignUpView() and tokens then
				textSize = tokens.textBodySize
			end
			local color = p.Theme.TextDefault.Color
			local transparency = p.Theme.TextDefault.Transparency
			local color2 = p.Theme.BackgroundUIContrast.Color
			local transparency2 = p.Theme.BackgroundUIContrast.Transparency
			local textDefaultColor = p.Theme.TextDefault.Color

			local placeholderText = props.placeholderText
			local textInputType = props.textInputType
			local returnKeyType = props.returnKeyType

			local prefilledText = props.prefilledText or ""

			if
				textInputType == Enum.TextInputType.Password
				or enableAndroidPasswordSuggestion and textInputType == Enum.TextInputType.NewPassword
			then
				return Roact.createElement(PasswordBox, {
					Size = UDim2.new(1, 0, 1, 0),
					Color = color2,
					Transparency = transparency2,
					TextSize = textSize,
					TextColor = color,
					TextTransparency = transparency,
					TextXAlignment = Enum.TextXAlignment.Left,
					Text = "",
					PlaceholderText = placeholderText,
					PlaceholderColor3 = nil,
					PlaceholderColor = textDefaultColor,
					ReturnKeyType = returnKeyType,
					ManualFocusRelease = false,
					CaptureFocusOnTapStart = props.captureFocusOnTapStart,
					Disabled = props.disabled,
					onChangeText = self.textInputChangedCallback,
					onFocused = self.onTextInputBoxFocused,
					onFocusLost = self.onTextInputBoxFocusLost,
					onMouseEnter = self.onMouseEnter,
					onMouseLeave = self.onMouseLeave,
					onReturnPressedFromOnScreenKeyboard = props.onReturnPressedFromOnScreenKeyboard,
					IsKeyboardOverlayUsed = props.IsKeyboardOverlayUsed,
					TextBoxRef = props.textBoxRef,
					CentralOverlayBlocksInput = props.centralOverlayBlocksInput,
					hidePassword = props.hidePassword,
					onToggleCallback = props.onToggleCallback,
					IsNewPassword = enableAndroidPasswordSuggestion
						and (
							textInputType == Enum.TextInputType.NewPassword
							or textInputType == Enum.TextInputType.NewPasswordShown
						),
				})
			end

			return Roact.createElement(GenericTextBox, {
				Size = UDim2.new(1, 0, 1, 0),
				Text = prefilledText,
				Font = font,
				TextSize = textSize,
				TextColor = color,
				TextTransparency = transparency,
				TextXAlignment = Enum.TextXAlignment.Left,
				ClearTextOnFocus = false,
				Color = color2,
				Transparency = transparency2,
				TextInputType = textInputType,
				openTypeFeatures = if GetFFlagLuaAppEnableOpenTypeSupport() and GetFFlagLuaAppEnableOpenTypeSignUpPageFix()
					then OpenTypeSupport:getUserNameStylisticAlternative()
					else nil,

				ReturnKeyType = returnKeyType,
				PaddingX = 12,
				PaddingY = 7,
				PlaceholderText = placeholderText,
				PlaceholderColor = textDefaultColor,
				onChangeText = self.textInputChangedCallback,
				onFocused = self.onTextInputBoxFocused,
				onFocusLost = self.onTextInputBoxFocusLost,
				onMouseEnter = self.onMouseEnter,
				onMouseLeave = self.onMouseLeave,
				onReturnPressedFromOnScreenKeyboard = props.onReturnPressedFromOnScreenKeyboard,
				NextSelectionDown = props.NextSelectionDown,
				TextBoxRef = props.textBoxRef,
			})
		end)
	end

	function self.textInputBoxFoundation()
		local props = self.props
		local foundationInputSize
		local foundationIconTrailing
		if FFlagAuthValidatorStyleOverrides then
			foundationInputSize = props.foundationInputSize
			foundationIconTrailing = props.foundationIconTrailing
		end

		return Roact.createElement(TextInput, {
			LayoutOrder = 1,
			width = UDim.new(1, 0),
			size = foundationInputSize,
			iconTrailing = foundationIconTrailing,
			label = "",
			text = self.foundationProxyText or "",
			placeholder = props.placeholderText,
			textInputType = props.textInputType,
			hasError = self.isInErrorState(),
			isDisabled = props.disabled,
			onChanged = self.foundationTextInputChangedCallback,
			onFocusGained = self.onTextInputBoxFocused,
			onFocusLost = self.onTextInputBoxFocusLost,
			onReturnPressed = props.onReturnPressedFromOnScreenKeyboard,
			textBoxRef = self.foundationTextBoxRef,

			inputRef = props.foundationInputRef,
			NextSelectionDown = props.NextSelectionDown,
		})
	end
end

function CollapsingTextInputValidator:isUsingFoundationTextInput()
	local props = self.props
	if FFlagAuthValidatorStyleOverrides then
		return props.useFoundationTextInput
	end

	return props.useFoundationTextInput and GetFFlagAuthCollapsingValidatorFoundationInput()
end

function CollapsingTextInputValidator:didMount()
	local props = self.props
	self.isMounted = true

	if self:isUsingFoundationTextInput() then
		self.bindFoundationTextBoxProxy()
	end

	self.motor = Otter.createGroupMotor({
		issueSummaryTextTransparency = 1,
		issueFullListTextTransparency = 1,
		issueCheckmarkTransparency = 1,
		issueTrackerHeight = 0,
	})
	self.motor:onStep(function(data)
		self.updateIssueSummaryTextTransparency(data.issueSummaryTextTransparency)
		self.updateIssueFullListTextTransparency(data.issueFullListTextTransparency)
		self.updateIssueCheckmarkTransparency(data.issueCheckmarkTransparency)
		self.updateIssueTrackerHeight(UDim2.new(1, 0, 0, data.issueTrackerHeight))
	end)

	self.motor:onComplete(function()
		local props = self.props
		if props.onAnimationStateChangeCallback then
			props.onAnimationStateChangeCallback(props.textInputType, false)
		end
	end)

	self.motor:start()

	local prefilledText = props.prefilledText
	if prefilledText and prefilledText ~= "" then
		self:setState({
			inputTextToValidate = prefilledText,
			isInputTextValid = InputValidity.Unvalidated,
			interactionBegan = false,
		})
	end
end

function CollapsingTextInputValidator:didUpdate(p, data)
	local props = self.props
	if self:isUsingFoundationTextInput() and p.prefilledText ~= props.prefilledText then
		self.foundationTextInputChangedCallback(props.prefilledText or "")
	end

	if FFlagAuthValidatorRebindTextBoxRef and p.useFoundationTextInput ~= props.useFoundationTextInput then
		if self:isUsingFoundationTextInput() then
			self.bindFoundationTextBoxProxy()
		else
			self.foundationTextBoxProxy = nil
			self.foundationProxyText = nil
		end
	end

	local textBoxFocused = self.state.textBoxFocused
	local issueSummaryHeight = self.state.issueSummaryHeight
	local issueFullListHeight = self.state.issueFullListHeight
	local showDetailedError = props.showDetailedError

	local flag = data.validatedInputText ~= ""

	local flag2 = not textBoxFocused or not props.prerequisiteMet
	local flag3 = self.state.validatedInputText ~= ""

	local isInErrorState = computeIsInErrorState(props, self.state) -- inferred equivalent call
	local isInErrorState2 = computeIsInErrorState(p, data) -- inferred equivalent call

	if showDetailedError and isInErrorState then
		flag2 = false
		flag3 = true
	end

	local height
	if textBoxFocused or showDetailedError and isInErrorState then
		height = if props.prerequisiteMet then issueFullListHeight else issueSummaryHeight
	elseif isInErrorState then
		height = issueSummaryHeight
	else
		height = 0
	end

	local flag4 = false
	if props.pillClicked then
		issueSummaryHeight = 0
		height = 0
		local resetPillClicked = props.resetPillClicked
		assert(resetPillClicked, "pillClicked requires resetPillClicked")
		resetPillClicked()
		flag4 = true
	end

	if
		textBoxFocused ~= data.textBoxFocused
		or flag ~= flag3
		or showDetailedError and isInErrorState
		or isInErrorState ~= isInErrorState2
	then
		self.motor:setGoal({
			issueSummaryTextTransparency = Otter.spring(if flag2 then 0 else 1, self.springOptions),
			issueFullListTextTransparency = Otter.spring(if flag2 then 1 else 0, self.springOptions),
			issueCheckmarkTransparency = Otter.spring(if flag3 then 0 else 1, self.springOptions),
			issueTrackerHeight = Otter.spring(height, self.springOptions),
		})
		if props.onAnimationStateChangeCallback then
			props.onAnimationStateChangeCallback(props.textInputType, true)
		end
	elseif issueSummaryHeight ~= data.issueSummaryHeight or issueFullListHeight ~= data.issueFullListHeight then
		if flag4 then
			self.motor:setGoal({
				issueTrackerHeight = Otter.spring(height, self.springOptions),
			})
		else
			self.motor:setGoal({ issueTrackerHeight = Otter.instant(height) })
		end
		if props.onAnimationStateChangeCallback then
			props.onAnimationStateChangeCallback(props.textInputType, true)
		end
	end
end

function CollapsingTextInputValidator:willUnmount()
	local props = self.props
	self.isMounted = false
	self.motor:destroy()

	if
		self.foundationTextBoxProxy ~= nil
		and props.textBoxRef ~= nil
		and props.textBoxRef.current == self.foundationTextBoxProxy
	then
		props.textBoxRef.current = nil
		self.foundationTextBoxProxy = nil
	end
end

function CollapsingTextInputValidator:render()
	local props = self.props
	local layoutOrder = props.layoutOrder
	local titleTextKey = props.titleTextKey
	local summaryErrorTextKey = props.summaryErrorTextKey
	local validator = props.validator
	local validatorAdditionalProps = props.validatorAdditionalProps
	local inputTextToValidate = self.state.inputTextToValidate
	local tokens = props.tokens

	if not props.prerequisiteMet then
		inputTextToValidate = ""
	end

	local borderState = AuthStatefulRoundCornerBorder.BorderState.Default

	if self.isInErrorState() then
		borderState = AuthStatefulRoundCornerBorder.BorderState.Error
	elseif self.state.textBoxFocused then
		borderState = AuthStatefulRoundCornerBorder.BorderState.Focused
	elseif self.state.textBoxHover then
		borderState = AuthStatefulRoundCornerBorder.BorderState.Hover
	end

	local usingFoundationTextInput = self:isUsingFoundationTextInput()

	if FFlagAuthValidatorRebindTextBoxRef and usingFoundationTextInput and self.foundationProxyText == nil then
		self.foundationProxyText = self.state.inputTextToValidate
	end

	local paddingTopOverride, useTrailingPadding, colorContentOverride
	local useFoundationTitle, foundationTitleIsRequired, foundationTitleIsBold
	local foundationTitleSize
	if FFlagAuthValidatorStyleOverrides then
		paddingTopOverride = props.paddingTopOverride
		useTrailingPadding = props.useTrailingPadding
		colorContentOverride = props.colorContentOverride
		useFoundationTitle = props.useFoundationTitle
		foundationTitleSize = props.foundationTitleSize
		foundationTitleIsRequired = props.foundationTitleIsRequired
		foundationTitleIsBold = props.foundationTitleIsBold == true
	end

	return withStyle(function(p)
		local textSize = p.Font.BaseSize * p.Font.CaptionHeader.RelativeSize
		local contentGap = self.getContentGap()

		if GetFFlagLuaAppEnable10ftSignUpView() and tokens then
			textSize = tokens.textCaptionHeaderSize
		end

		return withLocalization({
			titleText = titleTextKey,
			summaryErrorText = summaryErrorTextKey,
		})(function(options)
			return Roact.createElement(FitChildren.FitFrame, {
				LayoutOrder = layoutOrder,
				Size = UDim2.new(1, 0, 0, 0),
				fitAxis = FitChildren.FitAxis.Height,
				BackgroundTransparency = 1,
				[Roact.Ref] = self.getFrameRef(),
				[Roact.Change.AbsolutePosition] = self.onPositionChanged,
			}, {
				UIListLayout = Roact.createElement("UIListLayout", {
					FillDirection = Enum.FillDirection.Vertical,
					SortOrder = Enum.SortOrder.LayoutOrder,
					Padding = UDim.new(0, contentGap),
				}),
				Padding = Roact.createElement("UIPadding", {
					PaddingTop = UDim.new(0, paddingTopOverride or 5),
					PaddingBottom = if useTrailingPadding
						then self.issueTrailingPadding
						else UDim.new(
							0,
							if props.paddingBottomOverride then props.paddingBottomOverride else 5
						),
				}),

				Title = if useFoundationTitle
					then Roact.createElement(InputLabel, {
						LayoutOrder = 0,
						Text = if foundationTitleIsBold
							then formatBoldRichText(options.titleText or "")
							else options.titleText or "",
						RichText = foundationTitleIsBold,
						isRequired = foundationTitleIsRequired,
						size = foundationTitleSize,
					})
					else Roact.createElement(FitTextLabel, {
						LayoutOrder = 0,
						Size = UDim2.new(1, 0, 0, 0),
						fitAxis = FitChildren.FitAxis.Height,
						BackgroundTransparency = 1,
						Text = options.titleText or "",
						TextWrapped = true,
						Font = p.Font.CaptionHeader.Font,
						TextSize = textSize,
						TextColor3 = p.Theme.TextEmphasis.Color,
						TextTransparency = p.Theme.TextEmphasis.Transparency,
						TextXAlignment = Enum.TextXAlignment.Left,
					}),
				TextInputBox = if usingFoundationTextInput
					then Roact.createElement(self.textInputBoxFoundation)
					else Roact.createElement(AuthStatefulRoundCornerBorder, {
						size = UDim2.new(
							1,
							0,
							0,
							if GetFFlagLuaAppEnable10ftSignUpView() and tokens then tokens.textboxHeight else 36
						),
						layoutOrder = 1,

						borderState = borderState,
					}, {
						textbox = Roact.createElement(self.textInputBoxWithBorder),
						loadingSpinner = if props.shouldShowLoadingIcon
							then Roact.createElement(Loading, {
								size = IconSize.Small,
								Position = UDim2.new(1, -22, 0.5, 0),
								AnchorPoint = Vector2.new(0.5, 0.5),
							})
							else nil,
					}),

				RegisterTitleAuditContent = if GetFFlagEnableAuditForSinglePageSignUp() and props.enableAuditContentCapture and RegisterAuditContent
					then Roact.createElement(RegisterAuditContent, {
						translationKey = titleTextKey,
						translatedSourceString = options.titleText,
					})
					else nil,

				AnimatedWrapper = Roact.createElement("Frame", {
					LayoutOrder = 2,
					BackgroundTransparency = 1,
					ClipsDescendants = true,
					Size = self.issueTrackerHeight,
				}, {
					Padding = Roact.createElement("UIPadding", {
						PaddingRight = UDim.new(0, 12),
						PaddingLeft =
							if GetFFlagEnableAuthStatefulTextInputUpdates() then UDim.new(0, 0) else UDim.new(0, 12),
					}),
					IssueSummaryWrapper = Roact.createElement(FitChildren.FitFrame, {
						LayoutOrder = 2,
						Size = UDim2.new(1, 0, 0, 0),
						fitAxis = FitChildren.FitAxis.Height,
						BackgroundTransparency = 1,
						[Roact.Change.AbsoluteSize] = self.onIssueSummarySizeChange,
					}, {
						IssueSummaryText = self.isInErrorState() and Roact.createElement(FitTextLabel, {
							Size = UDim2.new(1, 0, 0, 0),
							fitAxis = FitChildren.FitAxis.Height,
							BackgroundTransparency = 1,
							Text = options.summaryErrorText or "",
							TextWrapped = true,
							Font = p.Font.CaptionBody.Font,
							TextSize = p.Font.BaseSize * p.Font.CaptionBody.RelativeSize,
							TextColor3 = p.Theme.Alert.Color,
							TextTransparency = self.issueSummaryTextTransparency,
							TextXAlignment = Enum.TextXAlignment.Left,
						}),
					}),
					IssueTrackerWrapper = Roact.createElement(FitChildren.FitFrame, {
						LayoutOrder = 2,
						Size = UDim2.new(1, 0, 0, 0),
						fitAxis = FitChildren.FitAxis.Height,
						BackgroundTransparency = 1,
						[Roact.Change.AbsoluteSize] = self.onIssueFullListSizeChange,
					}, {
						IssueTracker = Roact.createElement(IssueTracker, {
							validator = validator,
							validatorAdditionalProps = validatorAdditionalProps,
							textToValidate = inputTextToValidate,
							onTextValidated = self.onTextValidated,
							contentTransparency = self.issueFullListTextTransparency,
							checkmarkTransparency = self.issueCheckmarkTransparency,
							updateIssueCondition = props.updateIssueCondition,
							debounceTime = if FFlagSignUpTrackFailedRequest then props.debounceTime else nil,
							colorContentOverride = colorContentOverride,
						}),
					}),
				}),
			})
		end)
	end)
end

return CollapsingTextInputValidator