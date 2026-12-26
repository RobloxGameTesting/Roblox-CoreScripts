local Moments = script:FindFirstAncestor("Moments")
local parent = Moments.Parent

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local Foundation = require(parent.Foundation)
local InputHandlers = require(parent.InputHandlers)
local Localization = require(parent.Localization)
local React = require(parent.React)
local ReactFocusNavigation = require(parent.ReactFocusNavigation)

local useNotInterestedSheetViewModel = require(script.Parent.useNotInterestedSheetViewModel)

local Button = Foundation.Button
local Sheet = Foundation.Sheet
local Text = Foundation.Text
local TextArea = Foundation.TextArea
local View = Foundation.View
local ButtonVariant = Foundation.Enums.ButtonVariant
local FillBehavior = Foundation.Enums.FillBehavior
local useLocalization = Localization.Hooks.useLocalization
local FocusNavigationEventNameEnum = FocusNavigationUtils.FocusNavigationEventNameEnum

local eventMap = {
	[Enum.KeyCode.ButtonB] = FocusNavigationEventNameEnum.NavigateBack,
	[Enum.KeyCode.Escape] = FocusNavigationEventNameEnum.NavigateBack,
}

local list = {
	"irrelevant",
	"boring",
	"offensive",
	"misleading",
	"other",
}

local options = {
	title = "Feature.Moments.Title.NotInterested",
	irrelevant = "Feature.Moments.Label.NotInterested.Irrelevant",
	boring = "Feature.Moments.Label.NotInterested.Boring",
	offensive = "Feature.Moments.Label.NotInterested.Offensive",
	misleading = "Feature.Moments.Label.NotInterested.Misleading",
	other = "Feature.Moments.Label.NotInterested.Other",
	otherTitle = "Feature.Moments.Title.NotInterested.TellUsMore",
	otherPlaceholder = "Feature.Moments.Placeholder.NotInterested.TellUsMore",
	submit = "Feature.Moments.Action.Submit",
}

local function FeedbackInput(props)
	local ref = React.useRef(nil)

	React.useEffect(function()
		local current = ref.current
		if current ~= nil then
			current.focus()
		end
	end, {})

	return React.createElement(
		View,
		{ tag = "size-full-0 auto-y padding-top-xsmall" },
		{
			TextArea = React.createElement(TextArea, {
				label = "",
				numLines = 4,
				placeholder = props.placeholder,
				text = props.text,
				onChanged = props.onChanged,
				width = UDim.new(1, 0),
				textBoxRef = ref,
				testId = "moments-not-interested-other-textarea",
			}),
		}
	)
end

local function NotInterestedSheetView(props)
	local localization = useLocalization(options)
	local showOtherFeedback = props.showOtherFeedback
	local onClose = props.onClose
	local eventHandlers = React.useMemo(function()
		return {
			[FocusNavigationEventNameEnum.NavigateBack] = {
				handler = InputHandlers.onRelease(function(object)
					onClose()
					object:cancel()
				end),
			},
		}
	end, { onClose })
	local ref = FocusNavigationUtils.useFocusRoot({
		surfaceIdentifier = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum.PopUp,
		isAutoFocusRoot = true,
		eventMap = eventMap,
		eventHandlers = eventHandlers,
	})

	local children = {}
	if not showOtherFeedback then
		for i = 1, #list do
			local item = list[i]
			children[item] = React.createElement(View, {
				LayoutOrder = i,
				tag = "row align-y-center size-full-0 auto-y padding-medium radius-medium",
				onActivated = function()
					props.onSelectOption(item)
				end,
				testId = `moments-not-interested-option-{item}`,
			}, {
				Label = React.createElement(Text, {
					Text = localization[item],
					tag = "auto-xy text-body-large content-emphasis",
				}),
			})
		end
	end

	return React.createElement(Sheet.Root, {
		isOpen = true,
		onClose = onClose,
		ref = ref,
		testId = "moments-not-interested-options-sheet",
	}, {
		Header = React.createElement(Sheet.Header, nil, {
			Title = React.createElement(Text, {
				Text = if showOtherFeedback then localization.otherTitle else localization.title,
				tag = "auto-xy text-heading-small content-emphasis",
			}),
		}),
		Content = React.createElement(Sheet.Content, nil, {
			FeedbackInput = if showOtherFeedback
				then React.createElement(FeedbackInput, {
					text = props.otherText,
					onChanged = props.onOtherTextChanged,
					placeholder = localization.otherPlaceholder,
				})
				else nil,

			OptionsList = if not showOtherFeedback
				then React.createElement(
					View,
					{ tag = "col gap-small size-full-0 auto-y padding-bottom-large" },
					children
				)
				else nil,
		}),

		Actions = if showOtherFeedback
			then React.createElement(Sheet.Actions, nil, {
				SubmitButton = React.createElement(Button, {
					text = localization.submit,
					variant = ButtonVariant.Emphasis,
					fillBehavior = FillBehavior.Fill,
					onActivated = props.onSubmitOther,
					testId = "moments-not-interested-other-submit",
				}),
			})
			else nil,
	})
end

return React.memo(NotInterestedSheetView)