local UserInputService = game:GetService("UserInputService")

local Package = script.Parent.Parent.Parent
local parent = Package.Parent

local React = require(parent.React)
local Foundation = require(parent.Foundation)
local ConfigTypes = require(Package.Configs.ConfigTypes)
local ExtraKeysEnum = require(Package.Enums.ExtraKeysEnum)
local Localization = require(parent.Localization)
local Constants = require(Package.Constants)
local FFlagHelpPageCCL = require(Package.Flags.FFlagHelpPageCCL)
local useLocalizedLabels = require(Package.Hooks.useLocalizedLabels)

local View = Foundation.View
local Text = Foundation.Text
local useTokens = Foundation.Hooks.useTokens
local useLocalization = Localization.Hooks.useLocalization
local KEYCODE_ORDER = Constants.HELP_PAGE.KEYCODE_ORDER

local function getKeyCodeName(keyCode)
	if Constants.HELP_PAGE.KEYCODES_LOCALIZED[keyCode] then
		return {
			needsLocalization = true,
			keyCodeName = Constants.HELP_PAGE.KEYCODES_LOCALIZED[keyCode],
		}
	end
	if Constants.HELP_PAGE.KEYCODES_UNLOCALIZED[keyCode] then
		return {
			needsLocalization = false,
			keyCodeName = Constants.HELP_PAGE.KEYCODES_UNLOCALIZED[keyCode],
		}
	end
	local str = UserInputService:GetStringForKeyCode(keyCode)
	return {
		needsLocalization = false,
		keyCodeName = str,
	}
end

local function getKeycodeLayoutOrder(p) -- 4 equivalent calls inferred from this helper
	if KEYCODE_ORDER[p] then
		return KEYCODE_ORDER[p]
	elseif p ~= ExtraKeysEnum.DPad and p ~= ExtraKeysEnum.TouchPad then
		return p.Value
	end
	return math.huge
end

local function getDisplayableKeyCodes(combo)
	local keyCodes = {}

	for i = 1, #combo do
		local keyCode = combo[i]
		if keyCode ~= Enum.KeyCode.None and getKeyCodeName(keyCode).keyCodeName ~= "" then
			table.insert(keyCodes, keyCode)
		end
	end

	return keyCodes
end

local function KeyCodeComponent(props)
	local tokens = useTokens()
	local keyCodeName = getKeyCodeName(props.keyCode)

	local keyCodeNames = {}
	if keyCodeName.needsLocalization then
		keyCodeNames[keyCodeName.keyCodeName] = keyCodeName.keyCodeName
	end
	local localization = useLocalization(keyCodeNames)

	local text = keyCodeName.needsLocalization and localization[keyCodeName.keyCodeName] or keyCodeName.keyCodeName
	if props.addSeparator then
		text = Constants.HELP_PAGE.SEPARATORS.COMBO .. text
	end

	return React.createElement(Text, {
		tag = "auto-xy text-body-small text-wrap text-align-x-left",
		textStyle = if FFlagHelpPageCCL and props.disabled
			then tokens.Color.Extended.White.White_50
			else tokens.Color.Extended.White.White_100,
		Text = text,
	})
end

local function KeyCodeComboComponent(props)
	local tokens = useTokens()
	local displayableKeyCodes = getDisplayableKeyCodes(props.combo)

	local children = React.useMemo(function()
		local children = {}

		if props.addSeparator then
			table.insert(
				children,
				React.createElement(
					View,
					{ tag = "auto-xy", LayoutOrder = -math.huge, key = "separator" },
					{
						Separator = React.createElement(Text, {
							tag = "auto-xy text-body-small text-align-x-left text-truncate-end",
							textStyle = if FFlagHelpPageCCL and props.disabled
								then tokens.Color.Extended.White.White_50
								else tokens.Color.Extended.White.White_100,
							Text = Constants.HELP_PAGE.SEPARATORS.ALTERNATIVE,
						}),
					}
				)
			)
		end

		for layoutOrder, keyCode in ipairs(displayableKeyCodes) do
			table.insert(
				children,
				React.createElement(View, {
					tag = "auto-xy",
					LayoutOrder = layoutOrder,
					key = layoutOrder,
				}, {
					KeyCodeComponent = React.createElement(KeyCodeComponent, {
						keyCode = keyCode,
						addSeparator = layoutOrder ~= 1,

						disabled = props.disabled,
					}),
				})
			)
		end

		return children
	end, {
		displayableKeyCodes,
		props.addSeparator,
		props.disabled,
		tokens.Color.Extended.White.White_50,
		tokens.Color.Extended.White.White_100,
	})

	return React.createElement(View, { tag = "row wrap auto-xy" }, children)
end

local function InputComponent(props)
	local children = React.useMemo(function()
		for _, list in ipairs(props.input) do
			table.sort(list, function(a, b)
				return getKeycodeLayoutOrder(a) < getKeycodeLayoutOrder(b) -- inferred equivalent call
			end)
		end

		table.sort(props.input, function(a, b): boolean
			if #a == #b then
				for i = 1, #a do
					if a[i] ~= b[i] then
						return getKeycodeLayoutOrder(a[i]) < getKeycodeLayoutOrder(b[i]) -- inferred equivalent call
					end
				end
				return false
			end
			return #a < #b
		end)

		local children = {}

		for layoutOrder, combo in ipairs(props.input) do
			if #getDisplayableKeyCodes(combo) == 0 then
				continue
			end
			local addSeparator = #children ~= 0

			table.insert(
				children,
				React.createElement(View, {
					tag = "auto-xy",
					LayoutOrder = layoutOrder,
					key = layoutOrder,
				}, {
					KeyCodeComboComponent = React.createElement(KeyCodeComboComponent, {
						combo = combo,
						addSeparator = addSeparator,
						layoutOrder = layoutOrder,
						disabled = props.disabled,
					}),
				})
			)
		end

		return children
	end, { props.input, props.disabled })

	return React.createElement(View, { tag = "row wrap auto-xy" }, children)
end

local function fn(p)
	local tokens = useTokens()
	local control = p.control
	local localizedLabels = useLocalizedLabels({ actionText = control.label })

	local keyboardInput = control.keyboardInput

	local input = React.useMemo(function()
		if keyboardInput == nil then
			return nil
		end

		local input = keyboardInput.input
		if input == nil then
			if UserInputService:GetPlatform() == Enum.Platform.OSX then
				return keyboardInput.macInput
			end
			input = keyboardInput.winInput
		end

		return input
	end, { keyboardInput })

	if keyboardInput == nil or input == nil then
		return nil
	end

	local disabled = control.disabled

	local white_
	if FFlagHelpPageCCL and disabled then
		white_ = tokens.Color.Extended.White.White_50
	else
		white_ = tokens.Color.Extended.White.White_100
	end

	local gray_
	if FFlagHelpPageCCL and disabled then
		gray_ = tokens.Color.Extended.Gray.Gray_1000
	else
		gray_ = tokens.Color.Extended.Gray.Gray_800
	end

	return React.createElement(View, {
		tag = {
			["row wrap flex-x-fill align-x-left align-y-center gap-small size-full-0 auto-y padding-small radius-xsmall clip"] = FFlagHelpPageCCL,
			["row wrap flex-fill align-x-left align-y-center gap-small size-full-1100 padding-x-small radius-xsmall clip"] = not FFlagHelpPageCCL,
		},
		backgroundStyle = gray_,
		LayoutOrder = keyboardInput.layoutOrder,
	}, {
		ActionLabelContainer = React.createElement(View, {
			tag = {
				["col align-x-left align-y-center auto-y"] = FFlagHelpPageCCL,
				["col align-x-left align-y-center"] = not FFlagHelpPageCCL,
			},
			LayoutOrder = 1,
		}, {
			ActionLabel = React.createElement(Text, {
				tag = "auto-xy text-title-small text-wrap text-align-x-left",
				textStyle = white_,
				Text = localizedLabels.actionText,
			}),
		}),
		InputLabelContainer = React.createElement(View, {
			tag = {
				["col align-x-left align-y-center auto-y"] = FFlagHelpPageCCL,
				["col align-x-left align-y-center"] = not FFlagHelpPageCCL,
			},
			LayoutOrder = 2,
			testId = "input-label-container",
		}, {
			InputLabel = React.createElement(InputComponent, {
				input = input,
				disabled = disabled,
			}),
		}),
	})
end

return React.memo(fn)