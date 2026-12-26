local EditProfile = script:FindFirstAncestor("EditProfile")
local parent = EditProfile.Parent
local React = require(parent.React)

local Foundation = require(parent.Foundation)
local View = Foundation.View
local Text = Foundation.Text
local TextArea = Foundation.TextArea

local TextKeys = require(EditProfile.Common.TextKeys)
local Constants = require(EditProfile.Common.Constants)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local function EditBio(props)
	local localization = useLocalization({
		AboutModalCaption = TextKeys.AboutModalCaption,
		AboutPlaceholder = TextKeys.AboutPlaceholder,
		PinLocked = TextKeys.PinLocked,
		ThrottleError = TextKeys.TooManyAttemptsTryAgainLater,
	})

	local text, setText = React.useState(props.bioText)
	local hasError, setHasError = React.useState(string.len(props.bioText) >= 1000)

	local function textChanged(text: string) -- 1 equivalent call inferred from this helper
		local result = string.len(text)

		setText(text)
		setHasError(result > 1000)

		if props.onDataChange then
			props.onDataChange(string.sub(text, 1, 1000))
		end
	end

	local v
	if props.errorCode == Constants.DescriptionErrorCodes.PinLocked then
		v = localization.PinLocked
	else
		v = localization.ThrottleError
	end

	return React.createElement(
		View,
		{ tag = "col size-full-0 auto-y gap-large" },
		{
			Caption = React.createElement(Text, {
				tag = "text-body-medium text-wrap size-full-0 auto-y text-align-x-left",
				Text = localization.AboutModalCaption,
			}),

			BioTextArea = React.createElement(TextArea, {
				text = text,
				width = UDim.new(1, 0),
				onChanged = function(text)
					textChanged(text) -- inferred equivalent call
				end,
				hint = if props.errorCode then v else string.format("%d/%d", string.len(text), 1000),
				placeholder = localization.AboutPlaceholder,
				label = "",
				hasError = hasError or props.errorCode ~= nil,
				numLines = 4,
				textBoxRef = props.textBoxRef,
			}),
		}
	)
end

return EditBio