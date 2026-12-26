local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local Foundation = require(parent.Foundation)
local React = require(parent.React)

local chatTypes = require(BuildExperience.Chat.chatTypes)
local useChatAttachmentMenuViewModel = require(script.Parent.useChatAttachmentMenuViewModel)

local Chip = Foundation.Chip
local Menu = Foundation.Menu

local ChipSize = Foundation.Enums.ChipSize
local ChipVariant = Foundation.Enums.ChipVariant
local InputSize = Foundation.Enums.InputSize
local PopoverAlign = Foundation.Enums.PopoverAlign
local PopoverSide = Foundation.Enums.PopoverSide
local useScaledValue = Foundation.Hooks.useScaledValue

local defineFastInt = game:DefineFastInt("BuildChatAttachmentOverflowMenuWidth", 197)

local function ChatAttachmentOverflowMenu(props)
	local chatAttachmentMenuViewModel = useChatAttachmentMenuViewModel({
		items = props.items,
		isDisabled = false,
		testId = props.testId,
	})

	local ref = React.useRef(nil)
	local scaledValue = useScaledValue(defineFastInt)

	return React.createElement(React.Fragment, nil, {
		Chip = React.createElement(Chip, {
			ref = ref,
			LayoutOrder = props.LayoutOrder,
			onActivated = chatAttachmentMenuViewModel.onToggle,
			size = ChipSize.Medium,
			text = props.text,
			variant = ChipVariant.Standard,
			testId = props.testId,
		}),
		Menu = React.createElement(Menu, {
			ref = chatAttachmentMenuViewModel.focusRootRef,
			align = PopoverAlign.End,
			anchorRef = ref,
			isOpen = chatAttachmentMenuViewModel.isOpen,
			items = chatAttachmentMenuViewModel.items,
			onPressedOutside = chatAttachmentMenuViewModel.onClose,
			side = PopoverSide.Bottom,
			size = InputSize.Medium,
			width = UDim.new(0, scaledValue),
			testId = `{props.testId}.Menu`,
		}),
	})
end

return ChatAttachmentOverflowMenu