local AuthSignup = script:FindFirstAncestor("AuthSignup")
local parent = AuthSignup.Parent

local React = require(parent.React)
local useDispatch = require(parent.RoactUtils).Hooks.RoactRodux.useDispatch
local useRoactService = require(parent.RobloxAppHooks).useRoactService

local RoactServiceTags = require(parent.RoactServiceTags)
local RoactNetworking = RoactServiceTags.RoactNetworking

local UIBlox = require(parent.UIBlox)
local useDesignTokens = require(parent.Style).useDesignTokens
local useStyle = UIBlox.Core.Style.useStyle
local StyledTextLabel = UIBlox.App.Text.StyledTextLabel

local Foundation = require(parent.Foundation)
local TextInput = Foundation.TextInput
local Text = Foundation.Text
local useTokens = Foundation.Hooks.useTokens

local useLocalization = require(parent.Localization).Hooks.useLocalization

local AuthCommon = require(parent.AuthCommon)
local InputValidity = AuthCommon.Enums.InputValidity
local IssueCondition = AuthCommon.Enums.IssueCondition
local UIConstants = AuthCommon.Common.UIConstants

local debounce = require(AuthSignup.Util.debounce)

local SharedFlags = require(parent.SharedFlags)

local GetFFlagEnableMultiPageSignupV2Updates = SharedFlags.GetFFlagEnableMultiPageSignupV2Updates
local GetFFlagEnableLuafiedRecoveryFlow = SharedFlags.GetFFlagEnableLuafiedRecoveryFlow
local FFlagAuthStrictNilGuards = SharedFlags.FFlagAuthStrictNilGuards

local function AuthTextInputValidator(props)
	local designTokens = useDesignTokens()
	local tokens = useTokens()
	local dispatch = useDispatch()
	local roactService = useRoactService(RoactNetworking)
	local style = useStyle()

	local state, setState = React.useState("")
	local state2, setState2 = React.useState("")
	local state3, setState3 = React.useState(props.validator.getDefaultIssues())

	local state4, setState4 = React.useState(true)
	local state5, setState5 = React.useState(InputValidity.Unvalidated)
	local errorText, setErrorText = React.useState(nil)
	local state6, setState6 = React.useState(false)

	local callback = React.useCallback(
		debounce(function(p: string)
			setState2(p)
		end, props.debounceTime or 0.5),
		{ setState2 }
	)
	React.useEffect(function()
		if state2 ~= state then
			callback(state)
		end
	end, { state })

	local validationDependencies = { state2 }
	if GetFFlagEnableLuafiedRecoveryFlow() then
		local validationDependencies2 = props.validationDependencies
		if validationDependencies2 then
			for i = 1, #validationDependencies2 do
				validationDependencies[#validationDependencies + 1] = validationDependencies2[i]
			end
		end
	end

	React.useEffect(function()
		if #state2 == 0 then
			setState5(InputValidity.Unvalidated)
			setState3(props.validator.getDefaultIssues())
			return
		end

		dispatch(
			props.validator.validateFunction(roactService, state2, state3, props.validatorAdditionalProps)
		):andThen(function(data)
			local v = if data.InputValid then InputValidity.Valid else InputValidity.Invalid
			if state == data.Input and props.onTextChanged then
				props.onTextChanged(data.Input, v)
			end

			setState3(data.IssueCondition)
			setState5(v)
			setState(data.Input)
		end)
	end, validationDependencies)

	React.useEffect(function()
		if state5 ~= InputValidity.Invalid then
			setErrorText(nil)
			return
		end

		local v
		if props.validatorIssuePriorityList then
			for _, validatorIssuePriority in ipairs(props.validatorIssuePriorityList) do
				if state3[validatorIssuePriority] == IssueCondition.Problematic then
					v = validatorIssuePriority
					break
				end
			end
		else
			for k, state in pairs(state3) do
				if state == IssueCondition.Problematic then
					v = k
					break
				end
			end
		end

		if v == nil then
			setErrorText(nil)
			return
		end

		if props.onErrorShown then
			props.onErrorShown(v)
		end
		if props.validatorIssueMessageList then
			setErrorText(props.validatorIssueMessageList[v])
		else
			setErrorText(props.validator.getIssueMessageList()[v])
		end
	end, { state5 })

	React.useEffect(function()
		if GetFFlagEnableMultiPageSignupV2Updates() and state6 then
			local textBoxRef = props.textBoxRef
			if FFlagAuthStrictNilGuards then
				if textBoxRef and typeof(textBoxRef) == "table" and textBoxRef.current then
					textBoxRef.current.focus()
				end
			elseif textBoxRef.current and textBoxRef.current.focus then
				textBoxRef.current.focus()
			end

			setState6(false)
		end
	end, { state6 })

	local function onChanged(p: string)
		props.onTextChanged(p, InputValidity.Unvalidated)
		setState5(InputValidity.Unvalidated)
		setState(p)
	end

	local function getTextInputType() -- 1 equivalent call inferred from this helper
		if props.textInputType == Enum.TextInputType.Password then
			if state4 then
				return Enum.TextInputType.Password
			end
			return Enum.TextInputType.PasswordShown
		end
		return props.textInputType
	end

	local function getShowPasswordIconButton()
		if props.textInputType == Enum.TextInputType.Password then
			if state4 then
				return UIConstants.HIDE_PASSWORD_ICON, function()
					setState4(false)
					if GetFFlagEnableMultiPageSignupV2Updates() then
						setState6(true)
					end
				end
			end
			return UIConstants.SHOW_PASSWORD_ICON, function()
				setState4(true)
				if GetFFlagEnableMultiPageSignupV2Updates() then
					setState6(true)
				end
			end
		end
		return nil, nil
	end

	local localization = useLocalization({ errorText = errorText })

	local showPasswordIconButton, onActivated = getShowPasswordIconButton()
	local issue
	if state5 == InputValidity.Invalid and GetFFlagEnableLuafiedRecoveryFlow() and props.useFoundationTextForIssue then
		issue = React.createElement("Frame", {
			Size = UDim2.new(1, 0, 0, tokens.Size.Size_200),
			BackgroundTransparency = 1,
		}, {
			IssuePadding = React.createElement("UIPadding", {
				PaddingTop = UDim.new(0, props.foundationIssueTextPadding or 0),
			}),
			IssueText = React.createElement(Text, {
				Text = localization.errorText or "",
				fontStyle = tokens.Typography.CaptionSmall,
				textStyle = tokens.Color.System.Alert,
				Size = UDim2.new(1, 0, 0, 0),
				AutomaticSize = Enum.AutomaticSize.Y,
				TextXAlignment = Enum.TextXAlignment.Left,
				TextYAlignment = Enum.TextYAlignment.Center,
			}),
		})
	elseif state5 == InputValidity.Invalid then
		issue = React.createElement(StyledTextLabel, {
			text = localization.errorText or "",
			fontStyle = style.Font.BodySmall,
			colorStyle = style.Theme.Alert,
			automaticSize = Enum.AutomaticSize.XY,
			textWrapped = true,
		})
	end

	local offset = designTokens.Size.Size_100
	if GetFFlagEnableLuafiedRecoveryFlow() then
		offset = props.customPadding or designTokens.Size.Size_100
	end

	return React.createElement("Frame", {
		LayoutOrder = props.layoutOrder,
		Size = UDim2.new(1, 0, 0, 0),
		AutomaticSize = Enum.AutomaticSize.Y,
		BackgroundTransparency = 1,
	}, {
		UIListLayout = React.createElement("UIListLayout", {
			FillDirection = Enum.FillDirection.Vertical,
			SortOrder = Enum.SortOrder.LayoutOrder,
			Padding = UDim.new(0, offset),
			HorizontalFlex = Enum.UIFlexAlignment.Fill,
		}),
		TextInputBox = React.createElement(TextInput, {
			LayoutOrder = 1,
			textInputType = getTextInputType(), -- inferred equivalent call
			width = UDim.new(1, 0),
			text = props.initialText or "",
			placeholder = props.placeholder,
			onChanged = onChanged,
			iconTrailing = if GetFFlagEnableLuafiedRecoveryFlow() and props.hideIconButton then nil
				elseif showPasswordIconButton and onActivated then {
					name = showPasswordIconButton,
					onActivated = onActivated,
				}
				else nil,
			label = "",

			hasError = state5 == InputValidity.Invalid and #state > 0,
			textBoxRef = props.textBoxRef,

			size = props.size,
		}),
		IssueWrapper = React.createElement("Frame", {
			LayoutOrder = 3,
			Size = UDim2.new(
				1,
				0,
				0,
				GetFFlagEnableLuafiedRecoveryFlow() and props.issueHeight or designTokens.Size.Size_400
			),
			BackgroundTransparency = 1,
		}, { Issue = issue }),
	})
end

return AuthTextInputValidator