local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local LocalizationService = game:GetService("LocalizationService")

local Foundation = require(parent.Foundation)
local NumberLocalization = require(parent.Localization).NumberLocalization
local React = require(parent.React)
local SharedFlags = require(parent.SharedFlags)
local useLocalization = require(parent.Localization).Hooks.useLocalization

local LocalizationStrings = require(BuildExperience.LocalizationStrings)
local GetFFlagLuaAppEnableOpenTypeSupport = SharedFlags.GetFFlagLuaAppEnableOpenTypeSupport

local Button = Foundation.Button
local Chip = Foundation.Chip
local Icon = Foundation.Icon
local IconButton = Foundation.IconButton
local Text = Foundation.Text
local View = Foundation.View
local Sheet = Foundation.Sheet

local ButtonVariant = Foundation.Enums.ButtonVariant
local ChipSize = Foundation.Enums.ChipSize
local ChipVariant = Foundation.Enums.ChipVariant
local FillBehavior = Foundation.Enums.FillBehavior
local IconName = Foundation.Enums.IconName
local IconSize = Foundation.Enums.IconSize
local InputSize = Foundation.Enums.InputSize

local list = { 2000, 5000 }

local function formatNumber(value: number) -- 3 equivalent calls inferred from this helper
	return NumberLocalization.localize(string.format("%.0f", math.floor(value)), LocalizationService.RobloxLocaleId)
end

local function DailyLimitBottomSheetContent(props)
	local additionalUsed = props.additionalUsed or 0
	local localization = useLocalization({
		belowSpend = {
			LocalizationStrings.CREATOR_CREDIT_LIMIT_BELOW_SPEND,
			ALREADY_SPENT = formatNumber(additionalUsed), -- inferred equivalent call
		},
		confirm = LocalizationStrings.CREATOR_CREDIT_LIMIT_SHEET_CONFIRM,
		noLimit = LocalizationStrings.CREATOR_CREDIT_LIMIT_SHEET_NO_LIMIT,
		saveError = LocalizationStrings.CREATOR_CREDIT_SETTINGS_SAVE_ERROR,
		title = LocalizationStrings.CREATOR_CREDIT_LIMIT_SHEET_TITLE,
	})
	local belowSpend = localization.belowSpend
	local confirm = localization.confirm
	local noLimit = localization.noLimit
	local saveError = localization.saveError
	local title = localization.title
	local testId = props.testId or "creator-credit-limit-sheet"

	local initialValue = math.max(props.initialValue or 500, 100)
	local isSaving = props.isSaving == true

	local state, setState = React.useState(initialValue)
	local state2, setState2 = React.useState(props.initialIsNoLimit == true)

	local onActivated = React.useCallback(function()
		setState2(false)
		setState(function(x)
			return math.max(x - 500, 100)
		end)
	end, {})

	local onActivated2 = React.useCallback(function()
		setState2(false)
		setState(function(x)
			return x + 500
		end)
	end, {})

	local callback = React.useCallback(function(x: number)
		setState2(false)
		setState(math.max(x, 100))
	end, {})

	local onActivated3 = React.useCallback(function()
		setState2(true)
	end, {})

	local flag = not state2 and additionalUsed > state
	local text = if flag then belowSpend elseif props.saveError then saveError else nil

	local onActivated4 = React.useCallback(function()
		if state2 then
			props.onConfirm(nil)
			return
		end

		if state < additionalUsed then
			return
		end
		props.onConfirm(state)
	end, { state, additionalUsed, state2, props.onConfirm })

	local children = {
		NoLimit = React.createElement(Chip, {
			LayoutOrder = 1,
			text = noLimit,
			leading = IconName.CircleX,
			variant = ChipVariant.Standard,
			size = ChipSize.Medium,
			onActivated = onActivated3,
			isDisabled = isSaving,
			testId = `{testId}-preset-no-limit`,
		}),
	}
	for i, item in list do
		children[`Preset{item}`] = React.createElement(Chip, {
			LayoutOrder = 1 + i,
			text = formatNumber(item), -- inferred equivalent call
			leading = IconName.Robux,
			variant = ChipVariant.Standard,
			size = ChipSize.Medium,
			onActivated = function()
				callback(item)
			end,
			isDisabled = isSaving,
			testId = `{testId}-preset-{item}`,
		})
	end

	return React.createElement(Sheet.Root, {
		isOpen = true,
		preferCenterSheet = true,
		onClose = props.onCancel,
	}, {
		Header = React.createElement(Sheet.Header, { hasCloseAffordance = true }, {
			Title = React.createElement(Text, {
				Text = title,
				tag = "auto-xy text-heading-small content-emphasis",
			}),
		}),
		Content = React.createElement(Sheet.Content, nil, {
			Body = React.createElement(
				View,
				{ tag = "col gap-large size-full-0 auto-y" },
				{
					Stepper = React.createElement(
						View,
						{
							LayoutOrder = 1,
							tag = "row align-x-center align-y-center gap-large size-full-0 auto-y padding-y-medium",
						},
						{
							Minus = React.createElement(IconButton, {
								LayoutOrder = 1,
								icon = IconName.MinusSmall,
								isCircular = true,
								variant = ButtonVariant.Utility,
								size = InputSize.Medium,
								onActivated = onActivated,
								isDisabled = isSaving or state2 or state <= 100,
								testId = `{testId}-decrement`,
							}),
							ValueDisplay = React.createElement(
								View,
								{ LayoutOrder = 2, tag = "row align-y-center gap-small auto-xy" },
								{
									IconEl = React.createElement(Icon, {
										LayoutOrder = 1,
										name = if state2 then IconName.CircleX else IconName.Robux,
										size = IconSize.Large,
										tag = "auto-xy content-emphasis",
									}),
									Amount = React.createElement(Text, {
										LayoutOrder = 2,
										Text = if state2 then noLimit else formatNumber(state), -- inferred equivalent call
										tag = "auto-xy text-heading-medium content-emphasis",

										OpenTypeFeatures = GetFFlagLuaAppEnableOpenTypeSupport() and "tnum" or nil,
										testId = `{testId}-value`,
									}),
								}
							),
							Plus = React.createElement(IconButton, {
								LayoutOrder = 3,
								icon = IconName.PlusSmall,
								isCircular = true,
								variant = ButtonVariant.Utility,
								size = InputSize.Medium,
								onActivated = onActivated2,
								isDisabled = isSaving or state2,
								testId = `{testId}-increment`,
							}),
						}
					),
					Chips = React.createElement(
						View,
						{ LayoutOrder = 2, tag = "row align-x-center align-y-center gap-small size-full-0 auto-y" },
						children
					),
					Error = if text
						then React.createElement(Text, {
							LayoutOrder = 3,
							Text = text,
							tag = "size-full-0 auto-y text-caption-medium text-wrap text-align-x-center content-system-alert",
							testId = if flag then `{testId}-below-spend-error` else `{testId}-save-error`,
						})
						else nil,
				}
			),
		}),

		Actions = React.createElement(Sheet.Actions, nil, {
			Confirm = React.createElement(Button, {
				text = confirm,
				size = InputSize.Large,
				variant = ButtonVariant.Emphasis,
				fillBehavior = FillBehavior.Fill,
				onActivated = onActivated4,
				isDisabled = isSaving or flag,
				testId = `{testId}-confirm`,
			}),
		}),
	})
end

local function DailyLimitBottomSheet(props)
	if not props.isOpen then
		return nil
	end

	return React.createElement(DailyLimitBottomSheetContent, props)
end

return DailyLimitBottomSheet