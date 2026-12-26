local BuildExperience = script:FindFirstAncestor("BuildExperience")
local parent = BuildExperience.Parent

local FocusNavigationUtils = require(parent.FocusNavigationUtils)
local Foundation = require(parent.Foundation)
local React = require(parent.React)

local chatTypes = require(BuildExperience.Chat.chatTypes)
local FFlagBuildChatAttachmentTelemetry = require(BuildExperience.Flags.FFlagBuildChatAttachmentTelemetry)
local createComposerAttachmentTelemetry = require(script.Parent.createComposerAttachmentTelemetry)
local releaseFocusedTextBox = require(BuildExperience.utils.releaseFocusedTextBox)
local useClosableFocusRoot = require(BuildExperience.utils.useClosableFocusRoot)
local ChatAttachmentMenuView = require(script.Parent.ChatAttachmentMenuView)

local function useChatAttachmentMenuViewModel(props)
	local state, setState = React.useState(false)

	React.useEffect(function()
		if props.isDisabled then
			setState(false)
		end
	end, { props.isDisabled })

	local onClose = React.useCallback(function()
		setState(false)
	end, {})

	local onToggle = React.useCallback(function()
		releaseFocusedTextBox()
		setState(function(flag: boolean)
			return not flag
		end)
	end, {})

	local ref = if FFlagBuildChatAttachmentTelemetry then React.useRef(false) else nil
	local telemetry = if FFlagBuildChatAttachmentTelemetry then props.telemetry else nil

	local items = React.useMemo(function()
		local result = {}
		for _, item in props.items do
			local onActivated = assert(item.onActivated, `Attachment menu item "{item.id}" needs an onActivated`)
			table.insert(result, {
				id = item.id,
				text = item.text,
				icon = item.icon,
				onActivated = function()
					if FFlagBuildChatAttachmentTelemetry and telemetry ~= nil then
						telemetry.logMenuItemClick(item.id)
						ref.current = true
					end
					setState(false)
					onActivated()
				end,
			})
		end
		return result
	end, if FFlagBuildChatAttachmentTelemetry then { props.items, telemetry } else { props.items })

	local current = state and not props.isDisabled
	if FFlagBuildChatAttachmentTelemetry then
		local ref2 = React.useRef(false)
		React.useEffect(function()
			if current == ref2.current then
				return
			end
			ref2.current = current
			local refCurrent = ref.current
			ref.current = false
			if telemetry == nil then
				return
			end
			if current then
				telemetry.logMenuOpen()
			elseif not refCurrent and not props.isDisabled then
				telemetry.logMenuDismissed()
			end
		end, { current, telemetry, props.isDisabled })
	end

	local focusRootRef = useClosableFocusRoot({
		surfaceIdentifier = FocusNavigationUtils.FocusNavigableSurfaceIdentifierEnum.ContextualMenu,
		isOpen = current,
		onClose = onClose,
	})

	return React.useMemo(
		function()
			return {
				items = items,
				isOpen = current,
				isDisabled = props.isDisabled,
				onToggle = onToggle,
				onClose = onClose,
				focusRootRef = focusRootRef,
				LayoutOrder = props.LayoutOrder,
				testId = props.testId,
			}
		end,
		{ items, current, props.isDisabled, onToggle, onClose, focusRootRef, props.LayoutOrder, props.testId }
	)
end

return useChatAttachmentMenuViewModel