local EditProfile = script:FindFirstAncestor("EditProfile")
local parent = EditProfile.Parent
local React = require(parent.React)
local Foundation = require(parent.Foundation)
local View = Foundation.View
local Text = Foundation.Text
local TextInput = Foundation.TextInput
local IconName = Foundation.Enums.IconName

local TextKeys = require(EditProfile.Common.TextKeys)
local useLocalization = require(parent.Localization).Hooks.useLocalization
local Constants = require(EditProfile.Common.Constants)
local useDisplayNameText = require(EditProfile.Hooks.useDisplayNameText)
local LuauPolyfill = require(parent.LuauPolyfill)
local clearTimeout = LuauPolyfill.clearTimeout
local setTimeout = LuauPolyfill.setTimeout
local AnalyticsServiceV2 = require(EditProfile.Analytics.AnalyticsServiceV2)

local defineFastInt = game:DefineFastInt("MaxDisplayNameCharacters", 20)
local defineFastInt2 = game:DefineFastInt("MinDisplayNameCharacters", 3)
local defineFastInt3 = game:DefineFastInt("DisplayNameValidationNetworkDelay", 500)

local function EditDisplayName(props)
	local localization = useLocalization({ DisplayNameCaption = TextKeys.DisplayNameCaption })
	local displayNameText = useDisplayNameText()
	local text, setText = React.useState(props.initialDisplayName)
	local hasError, setHasError = React.useState(false)
	local state, setState = React.useState(displayNameText.displayNameChangeError)
	local state2, setState2 = React.useState(false)
	local ref = React.useRef(setTimeout(function() end, defineFastInt3))

	React.useEffect(function()
		if props.updateErrorState then
			props.updateErrorState(hasError or state2)
		end
	end, { hasError, state2 })

	React.useEffect(function()
		setText(props.initialDisplayName)
	end, { props.initialDisplayName })

	local function getErrorMessage(code: number)
		local errors = {
			[Constants.DisplayNameValidationErrorCodes.TooShort] = displayNameText.nameTooShortError,
			[Constants.DisplayNameValidationErrorCodes.TooLong] = displayNameText.nameTooLongError,
			[Constants.DisplayNameValidationErrorCodes.InvalidCharacters] = displayNameText.nameUnsupportedCharsError,
			[Constants.DisplayNameValidationErrorCodes.Moderated] = displayNameText.nameInappropriateError,
			[Constants.DisplayNameValidationErrorCodes.Throttled] = displayNameText.nameHasChangedError,
			[Constants.DisplayNameValidationErrorCodes.InvalidCharacterSetCombination] = displayNameText.displayNameChangeMixedCharactersError,
			[Constants.DisplayNameValidationErrorCodes.NameNotAvailable] = displayNameText.nameNotAvailableError,
		}
		return errors[code] or displayNameText.displayNameChangeError
	end

	local function textChanged(value: string)
		clearTimeout(ref.current)
		value = value or ""
		local v = utf8.len(value) or 0

		setText(value)
		setHasError(false)
		setState2(false)
		if v < defineFastInt2 then
			AnalyticsServiceV2.sendDisplayNameTooShort(value)
			setState(displayNameText.nameTooShortError)
			setHasError(true)
			return
		end
		if v > defineFastInt then
			setState(displayNameText.nameTooLongError)
			setHasError(true)
			return
		end

		setState2(true)
		ref.current = setTimeout(function()
			props.validateDisplayName(value)
				:andThen(function(_)
					setHasError(false)
					setState2(false)
					props.onDataChange(value)
				end)
				:catch(function(err)
					local code = -1
					if err and err.errors and err.errors[1] then
						code = err.errors[1].code or -1
					end
					AnalyticsServiceV2.sendFilteredDisplayName(value)
					setState(getErrorMessage(code))
					setHasError(true)
					setState2(false)
				end)
		end, defineFastInt3)
	end

	return React.createElement(View, {
		tag = "auto-y col gap-medium bg-transparent",
		LayoutOrder = 1,
		Size = UDim2.new(1, 0, 0, 0),
	}, {
		Caption = React.createElement(Text, {
			LayoutOrder = 1,
			Text = localization.DisplayNameCaption,
			tag = "text-body-medium text-wrap size-full-0 auto-y text-align-x-left",
		}),

		DisplayNameInput = React.createElement(TextInput, {
			text = text,
			LayoutOrder = 2,
			label = "",
			tag = "text-body-medium text-wrap size-full-0 auto-y text-align-x-left",
			width = UDim.new(1, 0),
			placeholder = props.initialDisplayName,
			hint = if hasError then state else string.format("%d/%d", utf8.len(text or "") or 0, defineFastInt),
			onChanged = function(value: string)
				textChanged(value)
			end,
			hasError = hasError,
			iconTrailing = if text and #text > 0
				then {
					name = IconName.CircleX,
					onActivated = function()
						textChanged("")
					end,
				}
				else nil,

			textBoxRef = props.textBoxRef,
		}),
	})
end

return EditDisplayName