local InExperienceSideSheet = script:FindFirstAncestor("InExperienceSideSheet")
local parent = InExperienceSideSheet.Parent

local React = require(parent.React)
local Signals = require(parent.Signals)
local SignalsReact = require(parent.SignalsReact)

local Localization = require(parent.Localization)
local useLocalization = Localization.Hooks.useLocalization

local Foundation = require(parent.Foundation)
local useTokens = Foundation.Hooks.useTokens
local isBuilderIcon = Foundation.Utility.isBuilderIcon
local Icon = Foundation.Icon
local IconSize = Foundation.Enums.IconSize
local Text = Foundation.Text
local View = Foundation.View

local Enums = require(InExperienceSideSheet.Common.Enums)
local FFlagSideSheetEmphasizeLeave = require(InExperienceSideSheet.Flags).FFlagSideSheetEmphasizeLeave

local ButtonWidth = Enums.ButtonWidth

local signal = Signals.createSignal(nil)

local function fn(transparency: number): number -- 1 equivalent call inferred from this helper
	return transparency + (1 - transparency) * 0.5
end

local function ShortcutButton(props)
	local tokens = useTokens()

	local localization = useLocalization({ label = props.label })
	local label = localization.label

	local signalState = SignalsReact.useSignalState(props.getIsEnabled)

	local name = SignalsReact.useSignalState(props.getShortcutIcon or signal)

	local onActivated = React.useCallback(function()
		local fn2 = props.getOnActivated()
		fn2()
	end, { props.getOnActivated })

	local size = IconSize.Medium
	local small = tokens.Gap.XSmall
	if isBuilderIcon(name) then
		size = IconSize.XLarge
		small = tokens.Gap.Small
	end

	local isEmphasized = FFlagSideSheetEmphasizeLeave and props.isEmphasized == true

	local background
	if isEmphasized then
		background = tokens.Color.ActionSoftEmphasis.Background
	else
		background = tokens.Color.ActionStandard.Background
	end

	local foreground
	if isEmphasized then
		foreground = tokens.Color.ActionSoftEmphasis.Foreground
	else
		foreground = tokens.Color.ActionStandard.Foreground
	end

	local isFull = (props.width or ButtonWidth.Full) == ButtonWidth.Full

	return React.createElement(View, {
		tag = {
			["row align-x-center align-y-center gap-small radius-medium"] = true,
			["bg-action-standard"] = not isEmphasized,
			["size-full-1000"] = isFull,
			["fill size-0-1000"] = not isFull,
		},
		layout = {
			FillDirection = Enum.FillDirection.Horizontal,
			Padding = UDim.new(0, small),
		},
		isDisabled = not signalState,
		backgroundStyle = if signalState
			then background
			else {
				Color3 = background.Color3,
				Transparency = fn(background.Transparency), -- inferred equivalent call
			},
		onActivated = onActivated,
		testId = if FFlagSideSheetEmphasizeLeave then props.testId else nil,
		LayoutOrder = props.layoutOrder,
	}, {
		ShortcutIcon = if name
			then React.createElement(Icon, {
				name = name,
				size = size,
				LayoutOrder = 1,
			})
			else nil,

		Text = React.createElement(Text, {
			tag = {
				["auto-x text-label-medium"] = true,
				["content-action-standard"] = not isEmphasized,
			},
			Text = label,
			textStyle = if signalState
				then foreground
				else {
					Color3 = foreground.Color3,
					Transparency = 0.5,
				},
			LayoutOrder = 2,
		}),
	})
end

return React.memo(ShortcutButton)